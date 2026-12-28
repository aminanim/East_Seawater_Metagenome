#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Quality assessment of the per-month viral contig sets, before clustering.
# CheckV is run again on the vOTU representatives after clustering
# (04_checkv_representatives.sh); that second run is the one whose tiers are
# reported in the manuscript.
#
# Input   votus/identification/<month>_combined_viral_contigs.fasta
# Output  votus/checkv_monthly/<month>/quality_summary.tsv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

for month in "${MONTHS[@]}"; do
    echo "[$(date +%T)] CheckV: ${month}"
    checkv end_to_end \
        "${VOTU_DIR}/identification/${month}_combined_viral_contigs.fasta" \
        "${VOTU_DIR}/checkv_monthly/${month}" \
        -d "$CHECKV_DB" \
        -t "$THREADS"
done

echo "Per-month CheckV complete."
