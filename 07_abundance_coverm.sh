#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# MAG relative abundance across the twelve months (Methods: "MAGs construction
# and quality assessment").
#
# Each monthly read set is mapped against the full set of 208 dereplicated MAGs,
# so every MAG receives an abundance value in every month regardless of which
# month it was binned from.
#
# The mapper is stated explicitly below. minimap2-sr is CoverM's own default for
# read-based coverage, so naming it changes nothing about the result, but it
# keeps the output independent of a future change to that default.
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
#         trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# Output  mags/coverm/<month>_coverm.tsv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"
mkdir -p "${MAG_DIR}/coverm"

for month in "${MONTHS[@]}"; do
    echo "[$(date +%T)] CoverM: ${month}"
    coverm genome \
        --coupled "$(trimmed_r1 "$month")" "$(trimmed_r2 "$month")" \
        --genome-fasta-directory "$GENOMES" \
        --genome-fasta-extension fa \
        --mapper minimap2-sr \
        --min-read-percent-identity 0.95 \
        --min-read-aligned-percent 0.75 \
        --methods relative_abundance rpkm tpm mean trimmed_mean \
        --threads "$THREADS" \
        --output-file "${MAG_DIR}/coverm/${month}_coverm.tsv"
done

echo "MAG abundance tables written to ${MAG_DIR}/coverm"
