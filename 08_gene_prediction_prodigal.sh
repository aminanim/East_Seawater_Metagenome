#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Protein-coding gene prediction for the 208 dereplicated MAGs. The predicted
# proteins are the input to every MAG annotation step that follows
# (09_functional_annotation.sh, 10_resistance_virulence_annotation.sh).
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
# Output  mags/prodigal/proteins/<mag>.faa
#         mags/prodigal/cds_nt/<mag>.fna
#         mags/prodigal/gff/<mag>.gff
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"
OUT="${MAG_DIR}/prodigal"

# Prodigal procedure. Single-genome mode is used because each input is one
# dereplicated MAG rather than a mixed-community assembly.
PRODIGAL_MODE="${PRODIGAL_MODE:-single}"

mkdir -p "${OUT}"/{proteins,cds_nt,gff}

for genome in "$GENOMES"/*.fa; do
    base=$(basename "$genome" .fa)
    prodigal \
        -i "$genome" \
        -a "${OUT}/proteins/${base}.faa" \
        -d "${OUT}/cds_nt/${base}.fna" \
        -o "${OUT}/gff/${base}.gff" \
        -f gff \
        -p "$PRODIGAL_MODE" \
        -q
done

echo "Predicted proteins for $(ls -1 "${OUT}/proteins"/*.faa | wc -l) MAGs"
