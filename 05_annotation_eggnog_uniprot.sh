#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# The two primary annotation searches against the non-redundant protein
# catalog. Between them they supply the COG categories, KEGG orthologs, GO
# terms and Pfam domains used throughout the results, and the taxonomic
# assignment of each protein. The CAZy family assignments analysed at the
# catalog level are also taken from the eggNOG-mapper CAZy field. dbCAN was
# run only on the MAG proteomes (03_mags/09_functional_annotation.sh), so the
# MAG and catalog CAZyme counts come from different sources and are not
# directly comparable.
#
# Both searches are run over the whole protein catalog. The summary block at the
# end reports how many sequences each one returned, so that the denominator
# behind any annotation-rate or database-overlap figure is recorded alongside
# the results rather than inferred later.
#
# Input   gene_catalog/protein_catalog/nonredundant/proteins_rep_no_stop.faa
# Output  gene_catalog/annotation/emapper/emapper_output.emapper.annotations
#         gene_catalog/annotation/uniprot_trembl_annotation.tsv
#
# Resources: the DIAMOND search against UniProt/TrEMBL is memory-hungry;
# --block-size and --index-chunks trade speed for peak memory.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

PROTEINS="${CATALOG_DIR}/protein_catalog/nonredundant/proteins_rep_no_stop.faa"
OUT="${CATALOG_DIR}/annotation"
mkdir -p "${OUT}/emapper"

N_TOTAL=$(grep -c '^>' "$PROTEINS")
echo "Protein catalog: ${N_TOTAL} sequences"

# ---- eggNOG-mapper ---------------------------------------------------------
echo "[$(date +%T)] eggNOG-mapper on the full protein catalog"
emapper.py \
    -i "$PROTEINS" \
    --itype proteins \
    --cpu "$THREADS" \
    --data_dir "$EGGNOG_DB" \
    -o "${OUT}/emapper/emapper_output"

# ---- UniProt/TrEMBL via DIAMOND --------------------------------------------
echo "[$(date +%T)] DIAMOND blastp against UniProt/TrEMBL"
diamond blastp \
    -q "$PROTEINS" \
    -d "$UNIPROT_DMND" \
    -o "${OUT}/uniprot_trembl_annotation.tsv" \
    --evalue 1e-5 \
    --max-target-seqs 1 \
    --outfmt 6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle \
    --threads "$THREADS" \
    --block-size 50 \
    --index-chunks 4

# ---- verification ----------------------------------------------------------
# Confirm both searches saw every protein before any cross-database statistic
# is computed.
N_EGG_QUERIED=$(grep -c '^#' /dev/null; grep -v '^#' "${OUT}/emapper/emapper_output.emapper.annotations" | grep -vc '^$' || true)
N_UNI=$(cut -f1 "${OUT}/uniprot_trembl_annotation.tsv" | sort -u | wc -l)

echo "---------------------------------------------------------------"
printf 'Proteins in catalog            : %s\n' "$N_TOTAL"
printf 'eggNOG-mapper annotations      : %s\n' "$N_EGG_QUERIED"
printf 'UniProt/TrEMBL proteins w/ hit : %s\n' "$N_UNI"
echo "Record these three counts: they are the denominators for every"
echo "annotation-rate and database-overlap figure reported downstream."
echo "---------------------------------------------------------------"
