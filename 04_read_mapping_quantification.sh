#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Each monthly read set is mapped against the non-redundant gene catalog and
# quantified. Two filtering stages are applied before counting:
#
#   1. -F 2308  discards unmapped reads, secondary alignments and supplementary
#               alignments, keeping one record per read.
#   2. -q 20 and the absence of the XS tag keep only reads that Bowtie2 placed
#      at a single locus. A catalog clustered at 95% identity still contains
#      near-identical genes, so multi-mapping reads would otherwise be assigned
#      arbitrarily among them and inflate the counts of whichever representative
#      won the tie.
#
# CoverM then applies the identity and alignment-length cut-offs.
#
# Input   gene_catalog/gene_catalog/nonredundant/genes_rep.fna
#         trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# Output  gene_catalog/remap/coverm/<month>.tsv.gz
#
# Resources: the catalog holds ~42.7 M sequences, so the Bowtie2 index must be
# built with --large-index and sorting needs a generous -m.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

GENES="${CATALOG_DIR}/gene_catalog/nonredundant/genes_rep.fna"
INDEX="${CATALOG_DIR}/gene_catalog/nonredundant/genes_rep_index"
OUT="${CATALOG_DIR}/remap"
mkdir -p "${OUT}"/{bam,coverm,logs,tmp}

# ---- index the catalog once ------------------------------------------------
if [[ ! -s "${INDEX}.1.bt2l" ]]; then
    echo "[$(date +%T)] Building large Bowtie2 index"
    bowtie2-build --large-index --threads "$THREADS" "$GENES" "$INDEX"
fi

for month in "${MONTHS[@]}"; do
    echo "[$(date +%T)] ${month}: mapping to the gene catalog"

    bowtie2 -x "$INDEX" \
        -1 "$(trimmed_r1 "$month")" \
        -2 "$(trimmed_r2 "$month")" \
        --threads "$THREADS" \
        --no-unal \
        2> "${OUT}/logs/${month}.bowtie2.log" \
      | samtools view -@ 4 -u -F 2308 - \
      | samtools sort -@ 8 -m 8G \
            -T "${OUT}/tmp/${month}" \
            -o "${OUT}/bam/${month}.bam" -

    samtools index -@ "$THREADS" "${OUT}/bam/${month}.bam"

    echo "[$(date +%T)] ${month}: retaining uniquely mapped reads (MAPQ >= 20)"
    samtools view -@ "$THREADS" -b \
        -q 20 \
        -e '!exists([XS])' \
        "${OUT}/bam/${month}.bam" \
        -o "${OUT}/bam/${month}.unique.bam"

    samtools index -@ "$THREADS" "${OUT}/bam/${month}.unique.bam"

    echo "[$(date +%T)] ${month}: CoverM"
    coverm contig \
        --bam-files "${OUT}/bam/${month}.unique.bam" \
        --methods count tpm length covered_fraction \
        --min-read-percent-identity 95 \
        --min-read-aligned-percent 75 \
        --min-read-aligned-length 50 \
        --threads "$THREADS" \
        --output-file "${OUT}/coverm/${month}.tsv"

    gzip -f --fast "${OUT}/coverm/${month}.tsv"
done

echo "Gene abundance tables written to ${OUT}/coverm"
