#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Four binners are run independently on each monthly metaSPAdes assembly:
#   - SemiBin2, using the pre-trained ocean model, from a Bowtie2 coverage BAM
#   - MetaBAT2, MaxBin2 and CONCOCT, via the MetaWRAP binning module
# The four bin sets per month are reconciled in 02_refinement.sh.
#
# Input   assemblies/metaspades/<month>/contigs.fasta
#         trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# Output  mags/binning/<month>/semibin/output_bins/
#         mags/binning/<month>/metawrap/{metabat2,maxbin2,concoct}_bins/
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

for month in "${MONTHS[@]}"; do
    contigs=$(monthly_contigs "$month")
    r1=$(trimmed_r1 "$month"); r2=$(trimmed_r2 "$month")
    workdir="${MAG_DIR}/binning/${month}"
    mkdir -p "${workdir}/mapping"

    # ---- coverage BAM for SemiBin2 ----------------------------------------
    bam="${workdir}/mapping/${month}.bam"
    if [[ ! -s "$bam" ]]; then
        echo "[$(date +%T)] ${month}: Bowtie2 index + coverage mapping"
        bowtie2-build --threads "$THREADS" "$contigs" "${workdir}/mapping/${month}_index"
        bowtie2 -x "${workdir}/mapping/${month}_index" -1 "$r1" -2 "$r2" \
            --threads "$THREADS" \
            | samtools sort -@ "$THREADS" -o "$bam"
        samtools index -@ "$THREADS" "$bam"
    fi

    # ---- SemiBin2 ----------------------------------------------------------
    echo "[$(date +%T)] ${month}: SemiBin2 (ocean model)"
    SemiBin2 single_easy_bin \
        --input-fasta "$contigs" \
        --input-bam "$bam" \
        --output "${workdir}/semibin" \
        --environment ocean \
        --threads "$THREADS"

    # ---- MetaWRAP: MetaBAT2, MaxBin2, CONCOCT ------------------------------
    # MetaWRAP's binning module requires uncompressed, _1/_2-suffixed FASTQ.
    echo "[$(date +%T)] ${month}: MetaWRAP binning (MetaBAT2, MaxBin2, CONCOCT)"
    mkdir -p "${workdir}/metawrap_reads"
    zcat "$r1" > "${workdir}/metawrap_reads/${month}_1.fastq"
    zcat "$r2" > "${workdir}/metawrap_reads/${month}_2.fastq"

    metawrap binning \
        -o "${workdir}/metawrap" \
        -t "$THREADS" \
        -a "$contigs" \
        --metabat2 --maxbin2 --concoct \
        "${workdir}/metawrap_reads/${month}_1.fastq" \
        "${workdir}/metawrap_reads/${month}_2.fastq"

    rm -rf "${workdir}/metawrap_reads"
done

echo "Binning complete for all twelve months."
