#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Open reading frames are called on the pooled contig set in metagenomic mode.
# Prodigal records whether each gene is truncated in its header: a gene is
# counted as complete when the header carries partial=00, meaning both a start
# and a stop codon were found. That flag is what the complete-versus-partial
# comparison in the manuscript is based on, so the GFF and FASTA headers must
# be kept.
#
# Input   gene_catalog/renamed_contigs/merged_all_contigs_prefixed.fa
# Output  gene_catalog/prodigal/predicted_genes.fna
#         gene_catalog/prodigal/predicted_proteins.faa
#         gene_catalog/prodigal/prodigal_output.gff
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"

OUT="${CATALOG_DIR}/prodigal"
mkdir -p "$OUT"

echo "[$(date +%T)] Prodigal (-p meta) on the pooled contigs"
prodigal \
    -i "${CATALOG_DIR}/renamed_contigs/merged_all_contigs_prefixed.fa" \
    -a "${OUT}/predicted_proteins.faa" \
    -d "${OUT}/predicted_genes.fna" \
    -o "${OUT}/prodigal_output.gff" \
    -f gff \
    -p meta

echo "Predicted genes:    $(grep -c '^>' "${OUT}/predicted_genes.fna")"
echo "Predicted proteins: $(grep -c '^>' "${OUT}/predicted_proteins.faa")"

# Count complete genes (partial=00) for the completeness comparison
echo "Complete genes (partial=00): $(grep -c 'partial=00' "${OUT}/predicted_genes.fna")"
