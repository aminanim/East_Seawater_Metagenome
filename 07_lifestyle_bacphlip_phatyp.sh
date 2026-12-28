#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Virulent versus temperate lifestyle is predicted with two independent tools.
# They are reported separately rather than merged: BACPHLIP returns a call for
# every input sequence, whereas PhaTYP leaves some unclassified, so the two
# denominators differ.
#
# The tools live in separate conda environments because of conflicting
# dependencies; adjust the environment names below for your installation.
#
# Input   votus/clustering/votu_representatives_mhq.fasta
# Output  votus/lifestyle/bacphlip/...bacphlip
#         votus/lifestyle/phatyp/phatyp_prediction.csv
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"

VOTU_FASTA="${VOTU_DIR}/clustering/votu_representatives_mhq.fasta"
OUT="${VOTU_DIR}/lifestyle"
mkdir -p "${OUT}/bacphlip" "${OUT}/phatyp"

CONDA_SH="${CONDA_SH:-$HOME/miniconda3/etc/profile.d/conda.sh}"
BACPHLIP_ENV="${BACPHLIP_ENV:-vir_lifestyle}"
PHATYP_ENV="${PHATYP_ENV:-phatyp}"
PHATYP_DIR="${PHATYP_DIR:-${DB_ROOT}/PhaTYP}"

# shellcheck disable=SC1090
source "$CONDA_SH"

# ---- BACPHLIP --------------------------------------------------------------
echo "[$(date +%T)] BACPHLIP"
conda activate "$BACPHLIP_ENV"
cp "$VOTU_FASTA" "${OUT}/bacphlip/"
bacphlip -i "${OUT}/bacphlip/$(basename "$VOTU_FASTA")" --multi_fasta
conda deactivate

# ---- PhaTYP ----------------------------------------------------------------
echo "[$(date +%T)] PhaTYP"
conda activate "$PHATYP_ENV"
cd "$PHATYP_DIR"

python preprocessing.py \
    --contigs "$VOTU_FASTA" \
    --midfolder "${OUT}/phatyp"

python PhaTYP.py \
    --out "${OUT}/phatyp/phatyp_prediction.csv" \
    --midfolder "${OUT}/phatyp"
conda deactivate

echo "Lifestyle prediction complete."
