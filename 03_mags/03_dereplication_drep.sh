#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# The 386 bins that met completeness >= 70% and contamination <= 10% across the
# twelve months are dereplicated at 95% ANI (species level), yielding the 208
# non-redundant MAGs reported in the manuscript.
#
# Input   mags/all_bins_70/*.fa
# Output  mags/drep_output/dereplicated_genomes/*.fa   (208 MAGs)
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

cd "${MAG_DIR}/all_bins_70"

echo "[$(date +%T)] dRep: $(ls -1 *.fa | wc -l) input bins"

dRep dereplicate "${MAG_DIR}/drep_output" \
    -g *.fa \
    -p "$THREADS" \
    --S_algorithm fastANI \
    -sa 0.95 \
    --completeness 70 \
    --contamination 10

echo "Dereplicated: $(ls -1 "${MAG_DIR}/drep_output/dereplicated_genomes"/*.fa | wc -l) MAGs"
