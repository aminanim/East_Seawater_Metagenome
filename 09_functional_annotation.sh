#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Orthology, KEGG and CAZyme annotation of the MAG proteomes. The KEGG
# assignments from eggNOG-mapper are what the family-level functional
# dissimilarity analysis (Bray-Curtis, PCoA, PERMANOVA) is built on.
#
# Input   mags/prodigal/proteins/<mag>.faa
# Output  mags/emapper/<mag>_emapper.emapper.annotations
#         mags/dbcan/<mag>/
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

PROTEINS="${MAG_DIR}/prodigal/proteins"
mkdir -p "${MAG_DIR}/emapper" "${MAG_DIR}/dbcan"

# ---- eggNOG-mapper ---------------------------------------------------------
for faa in "$PROTEINS"/*.faa; do
    base=$(basename "$faa" .faa)
    out="${MAG_DIR}/emapper/${base}_emapper.emapper.annotations"
    [[ -s "$out" ]] && continue

    echo "[$(date +%T)] eggNOG-mapper: ${base}"
    emapper.py \
        -i "$faa" \
        --itype proteins \
        --cpu "$THREADS" \
        --data_dir "$EGGNOG_DB" \
        -o "${MAG_DIR}/emapper/${base}_emapper"
done

# ---- dbCAN -----------------------------------------------------------------
for faa in "$PROTEINS"/*.faa; do
    base=$(basename "$faa" .faa)
    outdir="${MAG_DIR}/dbcan/${base}"
    [[ -d "$outdir" ]] && continue

    echo "[$(date +%T)] dbCAN: ${base}"
    run_dbcan CAZyme_annotation \
        --mode protein \
        --input_raw_data "$faa" \
        --output_dir "$outdir" \
        --db_dir "$DBCAN_DB" \
        --methods diamond,hmm,dbCANsub \
        --threads "$THREADS"
done

echo "Functional annotation complete."
