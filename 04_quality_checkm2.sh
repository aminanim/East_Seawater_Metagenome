#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Completeness and contamination of the 208 dereplicated MAGs. These values,
# together with the rRNA and tRNA counts from 06_rrna_trna.sh, determine the
# MIMAG quality tier of each genome.
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
# Output  mags/checkm2_results/quality_report.tsv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"

echo "[$(date +%T)] CheckM2 on $(ls -1 "$GENOMES"/*.fa | wc -l) MAGs"

checkm2 predict \
    --input "$GENOMES" \
    --output-directory "${MAG_DIR}/checkm2_results" \
    --extension fa \
    --database_path "$CHECKM2_DB" \
    --threads "$THREADS"

echo "Quality report: ${MAG_DIR}/checkm2_results/quality_report.tsv"
