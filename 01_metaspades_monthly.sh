#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# One metaSPAdes assembly per monthly library. These assemblies are the input to
# three branches: MAG binning (03_mags), viral contig identification (04_votus)
# and the pooled gene catalog (05_gene_catalog).
#
# Input   trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# Output  assemblies/metaspades/<month>/contigs.fasta
#
# Resources: -m is the memory cap in GB. Monthly assemblies were run with
# 800-900 GB available; reduce only if your libraries are smaller.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")
MEMORY_GB="${MEMORY_GB:-900}"

mkdir -p "${ASSEMBLY_DIR}/metaspades"

for month in "${MONTHS[@]}"; do
    outdir="${ASSEMBLY_DIR}/metaspades/${month}"
    if [[ -s "${outdir}/contigs.fasta" ]]; then
        echo "[$(date +%T)] metaSPAdes: ${month} already assembled, skipping"
        continue
    fi
    echo "[$(date +%T)] metaSPAdes: ${month}"

    metaspades.py \
        -1 "$(trimmed_r1 "$month")" \
        -2 "$(trimmed_r2 "$month")" \
        -o "$outdir" \
        -t "$THREADS" \
        -m "$MEMORY_GB"
done

echo "Monthly assemblies complete."
