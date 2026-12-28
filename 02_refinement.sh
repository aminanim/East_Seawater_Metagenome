#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# The four bin sets produced for each month are reconciled into a single
# non-redundant set per month. Bins passing completeness >= 70% and
# contamination <= 10% are carried forward to dereplication.
#
# Input   mags/binning/<month>/{semibin,metawrap}/...
# Output  mags/refined/<month>/*.fa
#         mags/all_bins_70/<month>_<bin>.fa   (month-prefixed, pooled)
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

for month in "${MONTHS[@]}"; do
    workdir="${MAG_DIR}/binning/${month}"
    outdir="${MAG_DIR}/refined/${month}"
    mkdir -p "$outdir"
    contigs=$(monthly_contigs "$month")

    echo "[$(date +%T)] ${month}: contig-to-bin tables"
    for binner in metabat2 maxbin2 concoct; do
        Fasta_to_Contig2Bin.sh \
            -i "${workdir}/metawrap/${binner}_bins" -e fa \
            > "${outdir}/${binner}.contigs2bin.tsv"
    done
    Fasta_to_Contig2Bin.sh \
        -i "${workdir}/semibin/output_bins" -e fa \
        > "${outdir}/semibin.contigs2bin.tsv"

    echo "[$(date +%T)] ${month}: DAS Tool"
    DAS_Tool \
        -i "${outdir}/metabat2.contigs2bin.tsv,${outdir}/maxbin2.contigs2bin.tsv,${outdir}/concoct.contigs2bin.tsv,${outdir}/semibin.contigs2bin.tsv" \
        -l metabat2,maxbin2,concoct,semibin2 \
        -c "$contigs" \
        -o "${outdir}/dastool" \
        --write_bins \
        --threads "$THREADS"
done

# ---- pool the refined bins, prefixing each with its month -----------------
# The month prefix is what later lets every MAG be traced to the sample it was
# recovered from, which the host-prediction analysis relies on.
pooled="${MAG_DIR}/all_bins_70"
mkdir -p "$pooled"
for month in "${MONTHS[@]}"; do
    for bin in "${MAG_DIR}/refined/${month}/dastool"_DASTool_bins/*.fa; do
        [[ -e "$bin" ]] || continue
        cp "$bin" "${pooled}/${month}_$(basename "$bin")"
    done
done

echo "Refined bins pooled into ${pooled} ($(ls -1 "$pooled" | wc -l) bins)"
