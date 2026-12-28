#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Two GTDB-Tk workflows are run on the 208 dereplicated MAGs:
#
#   classify_wf  assigns the GTDB taxonomy reported in the manuscript.
#   de_novo_wf   builds decorated reference trees (bacteria and archaea
#                separately) in the layout iPHoP requires to add user genomes
#                to its host database. Only needed for 04_votus.
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
# Output  mags/gtdbtk_classify/           taxonomy assignments
#         mags/gtdbtk_for_iphop/infer/    decorated trees for iPHoP
#
# Resources: de_novo_wf for the 184 bacterial MAGs places them against roughly
# 182,000 reference genomes and runs for days. The archaeal tree (24 MAGs) is
# comparatively quick.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"

# ---- 1. Taxonomy assignment ------------------------------------------------
echo "[$(date +%T)] GTDB-Tk classify_wf"
gtdbtk classify_wf \
    --genome_dir "$GENOMES" \
    --out_dir "${MAG_DIR}/gtdbtk_classify" \
    --mash_db "$GTDB_MASH_DB" \
    --extension fa \
    --cpus "$THREADS"

# ---- 2. De novo trees for the iPHoP host database --------------------------
echo "[$(date +%T)] GTDB-Tk de_novo_wf (archaea)"
gtdbtk de_novo_wf \
    --genome_dir "$GENOMES" \
    --archaea \
    --outgroup_taxon p__Altiarchaeota \
    --extension fa \
    --out_dir "${MAG_DIR}/gtdbtk_denovo_ar" \
    --cpus "$THREADS"

echo "[$(date +%T)] GTDB-Tk de_novo_wf (bacteria)"
gtdbtk de_novo_wf \
    --genome_dir "$GENOMES" \
    --bacteria \
    --outgroup_taxon p__Patescibacteriota \
    --extension fa \
    --out_dir "${MAG_DIR}/gtdbtk_denovo_bac" \
    --cpus "$THREADS"

# ---- 3. Assemble the directory iPHoP expects -------------------------------
iphop_tree_dir="${MAG_DIR}/gtdbtk_for_iphop/infer"
mkdir -p "$iphop_tree_dir"
cp "${MAG_DIR}/gtdbtk_denovo_ar/infer/gtdbtk.ar53.decorated.tree"*    "$iphop_tree_dir/"
cp "${MAG_DIR}/gtdbtk_denovo_bac/infer/gtdbtk.bac120.decorated.tree"* "$iphop_tree_dir/"

# Expect four files: two .decorated.tree and two .decorated.tree-taxonomy
ls -la "$iphop_tree_dir"
echo "GTDB-Tk complete."
