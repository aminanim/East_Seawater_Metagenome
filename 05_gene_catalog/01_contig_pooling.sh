#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# The twelve monthly metaSPAdes assemblies and the MEGAHIT co-assembly are
# pooled into one contig set. Every contig header is first prefixed with its
# source, so that a gene in the final catalog can always be traced back to the
# assembly it came from (e.g. apr_NODE_1422163_... or megahit_k141_...).
#
# Combining the two assembly strategies recovers more non-redundant and
# complete genes than either alone: the co-assembly contributes longer contigs
# and most of the cross-month shared clusters, while the monthly assemblies
# contribute month-specific sequence that the co-assembly misses.
#
# Input   assemblies/metaspades/<month>/contigs.fasta
#         assemblies/megahit/final.contigs.fa
# Output  gene_catalog/renamed_contigs/merged_all_contigs_prefixed.fa
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"

OUT="${CATALOG_DIR}/renamed_contigs"
mkdir -p "$OUT"

echo "[$(date +%T)] Prefixing co-assembly contigs"
seqkit replace -p "^" -r "megahit_" \
    "${ASSEMBLY_DIR}/megahit/final.contigs.fa" \
    -o "${OUT}/megahit_prefixed.fna"

for month in "${MONTHS[@]}"; do
    echo "[$(date +%T)] Prefixing ${month} contigs"
    seqkit replace -p "^" -r "${month}_" \
        "$(monthly_contigs "$month")" \
        -o "${OUT}/${month}_prefixed.fna"
done

echo "[$(date +%T)] Merging thirteen contig sets"
cat "${OUT}"/*_prefixed.fna > "${OUT}/merged_all_contigs_prefixed.fa"

echo "Pooled contigs: $(grep -c '^>' "${OUT}/merged_all_contigs_prefixed.fa")"
