#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Quality filtering of the twelve raw paired-end libraries with Trimmomatic.
# Only the paired output is carried forward; the unpaired reads are written but
# not used downstream.
#
# Input   raw_reads/<SRX>_<SRR>_{1,2}.fastq.gz
# Output  trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

mkdir -p "$TRIM_DIR"

for month in "${MONTHS[@]}"; do
    srx=$(sample_field "$month" srx)
    srr=$(sample_field "$month" srr)
    echo "[$(date +%T)] Trimmomatic: ${month} (${srr})"

    trimmomatic PE -threads "$THREADS" -phred33 \
        "${RAW_DIR}/${srx}_${srr}_1.fastq.gz" \
        "${RAW_DIR}/${srx}_${srr}_2.fastq.gz" \
        "${TRIM_DIR}/${srr}_R1_paired.fq.gz"   "${TRIM_DIR}/${srr}_R1_unpaired.fq.gz" \
        "${TRIM_DIR}/${srr}_R2_paired.fq.gz"   "${TRIM_DIR}/${srr}_R2_unpaired.fq.gz" \
        LEADING:20 TRAILING:20 SLIDINGWINDOW:4:20 MINLEN:50
done

echo "Quality filtering complete. Paired reads in ${TRIM_DIR}"
