#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Viral contigs from all twelve months are pooled and clustered into
# species-level vOTUs at the MIUViG threshold: >= 95% ANI over >= 85% of the
# shorter sequence.
#
# The three Vclust stages:
#   prefilter  k-mer pre-screen. The 0.80 cut-off sits deliberately below the
#              final 0.95 ANI target so its approximation error cannot discard
#              a true match.
#   align      exact ANI and aligned fraction. Vclust reports both pair
#              orientations; in the orientation where the shorter sequence is
#              the query, qcov equals the aligned fraction of the shorter
#              genome, which is the quantity MIUViG defines.
#   cluster    single-linkage clustering at the same thresholds.
#
# Input   votus/identification/<month>_combined_viral_contigs.fasta (all twelve)
# Output  votus/clustering/votu_clusters.tsv
#         votus/clustering/votu_representatives.fasta
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

workdir="${VOTU_DIR}/clustering"
mkdir -p "$workdir"
cd "$workdir"

pooled="12_months_viral_contigs.fasta"
if [[ ! -s "$pooled" ]]; then
    echo "[$(date +%T)] Pooling viral contigs from twelve months"
    cat "${VOTU_DIR}/identification/"*_combined_viral_contigs.fasta > "$pooled"
fi

echo "[$(date +%T)] Vclust prefilter"
vclust prefilter -i "$pooled" -o prefilter.tsv --min-ident 0.80 -t "$THREADS"

echo "[$(date +%T)] Vclust align"
vclust align -i "$pooled" -o ani.tsv --filter prefilter.tsv \
    --out-ani 0.95 --out-qcov 0.85 -t "$THREADS"
# also writes ani.ids.tsv alongside

echo "[$(date +%T)] Vclust cluster"
vclust cluster -i ani.tsv -o votu_clusters.tsv --ids ani.ids.tsv \
    --algorithm cd-hit --metric ani --ani 0.95 --qcov 0.85 -r

echo "[$(date +%T)] Extracting cluster representatives"
awk -F'\t' 'NR > 1 { print $2 }' votu_clusters.tsv | sort -u > representative_ids.txt
seqkit grep -f representative_ids.txt "$pooled" > votu_representatives.fasta

echo "vOTUs: $(grep -c '^>' votu_representatives.fasta)"
