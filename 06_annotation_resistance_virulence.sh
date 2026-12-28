#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Resistance and virulence annotation of the non-redundant protein catalog.
#
# These searches use BLAST+ blastp with a query-coverage cutoff and no
# amino-acid identity floor. The equivalent MAG-level searches
# (03_mags/10_resistance_virulence_annotation.sh) use DIAMOND --very-sensitive
# at 70 percent identity and 70 percent query and subject coverage. The two
# sets of counts therefore come from different tools under different cutoffs
# and must not be compared directly.
#
# Input   gene_catalog/protein_catalog/nonredundant/proteins_rep_no_stop.faa
# Output  gene_catalog/annotation/card/protein_catalog_CARD.txt
#         gene_catalog/annotation/vfdb/protein_catalog_VFDB.tsv
#         gene_catalog/annotation/bacmet/protein_catalog_bacmet.tsv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

PROTEINS="${CATALOG_DIR}/protein_catalog/nonredundant/proteins_rep_no_stop.faa"
OUT="${CATALOG_DIR}/annotation"
mkdir -p "${OUT}"/{card,vfdb,bacmet}

MIN_QCOV="${MIN_QCOV:-80}"   # percent query coverage, BLAST searches

# ---- BLAST databases -------------------------------------------------------
# Built once from the VFDB full protein set and the BacMet2 experimentally
# confirmed set. Skipped if they already exist.
for pair in "${VFDB_BLAST_DB}:VFDB_setB_pro.fas" "${BACMET_BLAST_DB}:BacMet2_EXP_database.fasta"; do
    prefix="${pair%%:*}"
    source_fasta="$(dirname "$prefix")/${pair##*:}"
    if [[ ! -s "${prefix}.pin" && ! -s "${prefix}.pdb" ]]; then
        echo "[$(date +%T)] makeblastdb: $(basename "$prefix")"
        makeblastdb -in "$source_fasta" -dbtype prot -out "$prefix"
    fi
done

# ---- CARD (antibiotic resistance) ------------------------------------------
echo "[$(date +%T)] RGI against CARD"
rgi main \
    --input_sequence "$PROTEINS" \
    --input_type protein \
    --output_file "${OUT}/card/protein_catalog_CARD" \
    --alignment_tool DIAMOND \
    --num_threads "$THREADS"

# ---- VFDB (virulence factors) ----------------------------------------------
echo "[$(date +%T)] blastp against VFDB"
blastp \
    -task blastp-fast \
    -query "$PROTEINS" \
    -db "$VFDB_BLAST_DB" \
    -evalue 1e-5 \
    -qcov_hsp_perc "$MIN_QCOV" \
    -max_target_seqs 1 \
    -max_hsps 1 \
    -num_threads "$THREADS" \
    -outfmt "6 qseqid sseqid pident length qlen qstart qend sstart send evalue bitscore qcovs stitle" \
    -out "${OUT}/vfdb/protein_catalog_VFDB.tsv" \
    2> "${OUT}/vfdb/protein_catalog_VFDB.log"

# ---- BacMet2 (metal and biocide resistance) --------------------------------
echo "[$(date +%T)] blastp against BacMet2"
blastp \
    -task blastp-fast \
    -query "$PROTEINS" \
    -db "$BACMET_BLAST_DB" \
    -evalue 1e-5 \
    -qcov_hsp_perc "$MIN_QCOV" \
    -max_target_seqs 1 \
    -max_hsps 1 \
    -num_threads "$THREADS" \
    -outfmt "6 qseqid sseqid pident length qlen qstart qend sstart send evalue bitscore qcovs stitle" \
    -out "${OUT}/bacmet/protein_catalog_bacmet.tsv" \
    2> "${OUT}/bacmet/protein_catalog_bacmet.log"

echo "---------------------------------------------------------------"
printf 'Proteins with a VFDB hit    : %s\n' "$(cut -f1 "${OUT}/vfdb/protein_catalog_VFDB.tsv" | sort -u | wc -l)"
printf 'Proteins with a BacMet2 hit : %s\n' "$(cut -f1 "${OUT}/bacmet/protein_catalog_bacmet.tsv" | sort -u | wc -l)"
echo "---------------------------------------------------------------"
