#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Methods — virulence factors (VFDB) and metal/biocide resistance (BacMet2)
#
# Three resistance and virulence searches against the 208 MAGs:
#   RGI      antibiotic resistance genes, against CARD, run on contigs
#   VFDB     virulence factors, DIAMOND blastp on predicted proteins
#   BacMet2  metal and biocide resistance, DIAMOND blastp on predicted proteins
#
# Both database searches apply the same stringent thresholds: >= 70% amino-acid
# identity over >= 70% of both the query and the subject, at e-value <= 1e-5,
# keeping a single best hit per protein. DIAMOND enforces these directly, so no
# post-hoc filtering step is needed.
#
# --very-sensitive is used because the alignment mode matters at a 70% identity
# floor: a faster mode misses borderline true hits that the threshold would
# otherwise accept.
#
# Note that the equivalent searches against the gene catalog
# (05_gene_catalog/06_annotation_resistance_virulence.sh) use BLAST+ and apply
# a coverage threshold only. The two are not interchangeable, and catalog-level
# and MAG-level hit counts are therefore not directly comparable.
#
# Input   mags/drep_output/dereplicated_genomes/*.fa  (RGI)
#         mags/prodigal/proteins/<mag>.faa            (VFDB, BacMet2)
# Output  mags/rgi_card/<mag>_rgi.txt
#         mags/vfdb/<mag>_VFDB.tsv
#         mags/bacmet/<mag>_BacMet_EXP.tsv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"
PROTEINS="${MAG_DIR}/prodigal/proteins"

# Hit-acceptance thresholds, applied identically to VFDB and BacMet2.
MIN_IDENTITY="${MIN_IDENTITY:-70}"   # percent amino-acid identity
MIN_QCOV="${MIN_QCOV:-70}"           # percent query coverage
MIN_SCOV="${MIN_SCOV:-70}"           # percent subject coverage

DIAMOND_FMT=(6 qseqid sseqid pident length evalue bitscore qcovhsp scovhsp stitle)

mkdir -p "${MAG_DIR}"/{rgi_card,vfdb,bacmet}

command -v diamond >/dev/null || { echo "diamond not found on PATH" >&2; exit 1; }

# ---- RGI against CARD ------------------------------------------------------
export RGI_DATA="$CARD_DB"
for genome in "$GENOMES"/*.fa; do
    base=$(basename "$genome" .fa)
    [[ -s "${MAG_DIR}/rgi_card/${base}_rgi.txt" ]] && continue

    echo "[$(date +%T)] RGI: ${base}"
    rgi main \
        --input_sequence "$genome" \
        --output_file "${MAG_DIR}/rgi_card/${base}_rgi" \
        --input_type contig \
        --num_threads "$THREADS"
done

# ---- VFDB (virulence factors) ----------------------------------------------
for faa in "$PROTEINS"/*.faa; do
    base=$(basename "$faa" .faa)
    [[ -s "${MAG_DIR}/vfdb/${base}_VFDB.tsv" ]] && continue

    echo "[$(date +%T)] VFDB: ${base}"
    diamond blastp \
        -d "$VFDB_DMND" \
        -q "$faa" \
        -o "${MAG_DIR}/vfdb/${base}_VFDB.tsv" \
        --evalue 1e-5 \
        --id "$MIN_IDENTITY" \
        --query-cover "$MIN_QCOV" \
        --subject-cover "$MIN_SCOV" \
        --max-target-seqs 1 \
        --very-sensitive \
        --threads "$THREADS" \
        --outfmt "${DIAMOND_FMT[@]}"
done

# ---- BacMet2 (metal and biocide resistance) --------------------------------
for faa in "$PROTEINS"/*.faa; do
    base=$(basename "$faa" .faa)
    [[ -s "${MAG_DIR}/bacmet/${base}_BacMet_EXP.tsv" ]] && continue

    echo "[$(date +%T)] BacMet2: ${base}"
    diamond blastp \
        -d "$BACMET_DMND" \
        -q "$faa" \
        -o "${MAG_DIR}/bacmet/${base}_BacMet_EXP.tsv" \
        --evalue 1e-5 \
        --id "$MIN_IDENTITY" \
        --query-cover "$MIN_QCOV" \
        --subject-cover "$MIN_SCOV" \
        --max-target-seqs 1 \
        --very-sensitive \
        --threads "$THREADS" \
        --outfmt "${DIAMOND_FMT[@]}"
done

echo "Resistance and virulence annotation complete."
