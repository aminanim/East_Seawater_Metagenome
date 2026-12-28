#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Merge the twelve monthly Bracken species tables into one matrix, then split it
# by domain. The prokaryotic and viral matrices are rarefied separately in R
# (06_downstream_analysis), because the two domains differ by more than an order
# of magnitude in read depth.
#
# NCBI taxids used:
#   2      Bacteria
#   2157   Archaea
#   1117   Cyanobacteria
#   10239  Viruses
#
# Note on viral filtering: Tokiviricetes and Coronaviridae were treated as
# misclassifications and removed. That removal is done in R on the merged table
# (lineage string match), not here, so that the number of species dropped is
# recorded alongside the rarefaction.
#
# Input   taxonomic_profiling/<month>_bracken_species.txt
# Output  taxonomic_profiling/merged_species.txt and per-domain subsets
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"

cd "$KRAKEN_DIR"

# Path to the KrakenTools scripts; adjust if they are not on PATH.
KRAKENTOOLS="${KRAKENTOOLS:-$(dirname "$(command -v combine_bracken_outputs.py)")}"

files=""
for month in "${MONTHS[@]}"; do
    files+=" ${month}_bracken_species.txt"
done
names=$(IFS=,; echo "${MONTHS[*]}")

echo "[$(date +%T)] Merging twelve Bracken tables"
python "${KRAKENTOOLS}/combine_bracken_outputs.py" \
    --files ${files} \
    --names "${names}" \
    -o merged_species.txt

echo "[$(date +%T)] Splitting by domain"

# Bacteria + Archaea
python "${KRAKENTOOLS}/filter_bracken.out.py" \
    -i merged_species.txt --include 2 2157 \
    -o bacteria_archaea_species.txt

# Cyanobacteria only
python "${KRAKENTOOLS}/filter_bracken.out.py" \
    -i merged_species.txt --include 1117 \
    -o cyanobacteria_species.txt

# Bacteria + Archaea excluding Cyanobacteria
python "${KRAKENTOOLS}/filter_bracken.out.py" \
    -i bacteria_archaea_species.txt --exclude 1117 \
    -o non_cyanobacteria_species.txt

# Viruses
python "${KRAKENTOOLS}/filter_bracken.out.py" \
    -i merged_species.txt --include 10239 \
    -o virus_species.txt

wc -l merged_species.txt bacteria_archaea_species.txt virus_species.txt
echo "Merged tables written to ${KRAKEN_DIR}"
