#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# rRNA and tRNA genes are predicted in both bacterial and archaeal mode for
# every MAG; the result matching the GTDB-Tk domain assignment is the one used.
# These counts are required to assign MIMAG quality tiers (a high-quality MAG
# needs the 5S, 16S and 23S rRNA genes and at least 18 tRNAs).
#
# Input   mags/drep_output/dereplicated_genomes/*.fa
# Output  mags/barrnap_{bac,arc}/<mag>.gff and <mag>_rRNA.fna
#         mags/trnascan_{bac,arc}/<mag>_trnas.txt
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENOMES="${MAG_DIR}/drep_output/dereplicated_genomes"
mkdir -p "${MAG_DIR}"/{barrnap_bac,barrnap_arc,trnascan_bac,trnascan_arc}

for genome in "$GENOMES"/*.fa; do
    base=$(basename "$genome" .fa)

    barrnap --kingdom bac --threads "$THREADS" \
        --outseq "${MAG_DIR}/barrnap_bac/${base}_rRNA.fna" "$genome" \
        > "${MAG_DIR}/barrnap_bac/${base}.gff"

    barrnap --kingdom arc --threads "$THREADS" \
        --outseq "${MAG_DIR}/barrnap_arc/${base}_rRNA.fna" "$genome" \
        > "${MAG_DIR}/barrnap_arc/${base}.gff"

    tRNAscan-SE --thread "$THREADS" -B \
        -o "${MAG_DIR}/trnascan_bac/${base}_trnas.txt" "$genome"

    tRNAscan-SE --thread "$THREADS" -A \
        -o "${MAG_DIR}/trnascan_arc/${base}_trnas.txt" "$genome"
done

echo "rRNA and tRNA prediction complete."
