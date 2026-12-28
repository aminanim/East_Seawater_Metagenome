#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# DEPENDS ON 03_mags. The 208 dereplicated MAGs are added to the iPHoP host
# database before prediction, so that a vOTU can be assigned to a genome
# recovered from the same water body. Host-virus pairs are predicted more
# reliably when both genomes come from the same environment, which is the
# reason for extending the database rather than using the public one alone.
#
# Requires the decorated GTDB-Tk de novo trees produced by
# 03_mags/05_taxonomy_gtdbtk.sh.
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
#         mags/gtdbtk_for_iphop/infer/
#         votus/clustering/votu_representatives_mhq.fasta
# Output  votus/iphop_output_with_mags/Host_prediction_to_genome_m90.csv
#         votus/iphop_output_with_mags/Host_prediction_to_genus_m90.csv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"
CUSTOM_DB="${MAG_DIR}/iphop_db_with_mags"

# ---- 1. Extend the iPHoP host database with the MAGs -----------------------
if [[ ! -d "$CUSTOM_DB" ]]; then
    echo "[$(date +%T)] iPHoP add_to_db"
    iphop add_to_db \
        --fna_dir "$GENOMES" \
        --gtdb_dir "${MAG_DIR}/gtdbtk_for_iphop" \
        --out_dir "$CUSTOM_DB" \
        --db_dir "$IPHOP_DB" \
        --num_threads "$THREADS"
fi

# ---- 2. Predict hosts against the extended database ------------------------
echo "[$(date +%T)] iPHoP predict"
iphop predict \
    --fa_file "${VOTU_DIR}/clustering/votu_representatives_mhq.fasta" \
    --db_dir "$CUSTOM_DB" \
    --out_dir "${VOTU_DIR}/iphop_output_with_mags" \
    --num_threads "$THREADS"

# Predictions are reported at a minimum confidence score of 90.
echo "Host predictions written to ${VOTU_DIR}/iphop_output_with_mags"
