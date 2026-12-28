#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# geNomad is used a second time here, now as a taxonomic classifier rather than
# a contig identifier, assigning each retained vOTU to a viral class and, where
# possible, family.
#
# Input   votus/clustering/votu_representatives_mhq.fasta
# Output  votus/genomad_taxonomy/
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

echo "[$(date +%T)] geNomad taxonomy of vOTU representatives"
genomad end-to-end \
    "${VOTU_DIR}/clustering/votu_representatives_mhq.fasta" \
    "${VOTU_DIR}/genomad_taxonomy" \
    "$GENOMAD_DB" \
    --threads "$THREADS"

echo "Taxonomy written to ${VOTU_DIR}/genomad_taxonomy"
