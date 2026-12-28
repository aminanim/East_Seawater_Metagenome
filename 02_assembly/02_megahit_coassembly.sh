#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Reads from all twelve libraries are concatenated and co-assembled. The
# resulting contigs are pooled with the twelve monthly metaSPAdes assemblies to
# build the gene catalog (see 05_gene_catalog/01_contig_pooling.sh).
#
# The co-assembly is run only for the catalog; MAG binning and viral contig
# identification both use the per-month assemblies.
#
# Input   trimmed_reads/<SRR>_R{1,2}_paired.fq.gz (all twelve)
# Output  assemblies/megahit/final.contigs.fa
#
# Resources: this is the longest single step in the pipeline — the published
# co-assembly ran for roughly 15 days and produced 2,664,127 contigs
# (5.84 Gbp, N50 2,271 bp) at --min-contig-len 1000.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

mkdir -p "${ASSEMBLY_DIR}/megahit_input"

merged_r1="${ASSEMBLY_DIR}/megahit_input/merged_R1.fq.gz"
merged_r2="${ASSEMBLY_DIR}/megahit_input/merged_R2.fq.gz"

if [[ ! -s "$merged_r1" ]]; then
    echo "[$(date +%T)] Concatenating twelve libraries"
    for month in "${MONTHS[@]}"; do
        cat "$(trimmed_r1 "$month")" >> "$merged_r1"
        cat "$(trimmed_r2 "$month")" >> "$merged_r2"
    done
fi

echo "[$(date +%T)] MEGAHIT co-assembly"
megahit \
    -1 "$merged_r1" \
    -2 "$merged_r2" \
    -o "${ASSEMBLY_DIR}/megahit" \
    -t "$THREADS" \
    --presets meta-sensitive \
    --min-contig-len 1000

echo "Co-assembly complete: ${ASSEMBLY_DIR}/megahit/final.contigs.fa"
