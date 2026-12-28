#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# CheckV on the vOTU representatives. The quality tiers reported in the
# manuscript come from this run: Complete, High-quality (>90% completeness) and
# Medium-quality (50-90%) vOTUs are retained; Low-quality and Not-determined
# vOTUs are excluded from all downstream analysis.
#
# Input   votus/clustering/votu_representatives.fasta
# Output  votus/checkv_representatives/quality_summary.tsv
#         votus/clustering/votu_representatives_mhq.fasta  (the retained set)
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

workdir="${VOTU_DIR}/clustering"

echo "[$(date +%T)] CheckV on vOTU representatives"
checkv end_to_end \
    "${workdir}/votu_representatives.fasta" \
    "${VOTU_DIR}/checkv_representatives" \
    -d "$CHECKV_DB" \
    -t "$THREADS"

echo "[$(date +%T)] Retaining Complete, High-quality and Medium-quality vOTUs"
awk -F'\t' 'NR > 1 && ($8 == "Complete" || $8 == "High-quality" || $8 == "Medium-quality") { print $1 }' \
    "${VOTU_DIR}/checkv_representatives/quality_summary.tsv" \
    > "${workdir}/mhq_ids.txt"

seqkit grep -f "${workdir}/mhq_ids.txt" \
    "${workdir}/votu_representatives.fasta" \
    > "${workdir}/votu_representatives_mhq.fasta"

echo "Retained vOTUs: $(grep -c '^>' "${workdir}/votu_representatives_mhq.fasta")"
echo "Tier counts:"
awk -F'\t' 'NR > 1 { print $8 }' \
    "${VOTU_DIR}/checkv_representatives/quality_summary.tsv" | sort | uniq -c
