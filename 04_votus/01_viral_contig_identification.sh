#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Three independent viral contig predictors are run on each monthly metaSPAdes
# assembly. Their outputs are concatenated per month; the union is carried
# forward, and redundancy between the three is resolved later by vOTU
# clustering (03_votu_clustering_vclust.sh) rather than here.
#
# Input   assemblies/metaspades/<month>/contigs.fasta
# Output  votus/identification/<month>/{virsorter2,vibrant,genomad}/
#         votus/identification/<month>_combined_viral_contigs.fasta
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

for month in "${MONTHS[@]}"; do
    contigs=$(monthly_contigs "$month")
    workdir="${VOTU_DIR}/identification/${month}"
    mkdir -p "$workdir"

    echo "[$(date +%T)] ${month}: VirSorter2"
    virsorter run \
        -w "${workdir}/virsorter2" \
        -i "$contigs" \
        --min-length 1500 \
        --include-groups dsDNAphage,ssDNA,NCLDV,RNA,lavidaviridae \
        -j "$THREADS" \
        all

    echo "[$(date +%T)] ${month}: VIBRANT"
    VIBRANT_run.py \
        -i "$contigs" \
        -f nucl \
        -t "$THREADS" \
        -folder "${workdir}/vibrant"\
        -virome

    echo "[$(date +%T)] ${month}: geNomad"
    genomad end-to-end \
        "$contigs" \
        "${workdir}/genomad" \
        "$GENOMAD_DB" \
        --threads "$THREADS"

    # ---- union of the three predictors, headers prefixed by tool and month --
    # The prefix is what makes each vOTU representative traceable to the month
    # and the caller it came from (e.g. oct__vibrant__NODE_2167...).
    combined="${VOTU_DIR}/identification/${month}_combined_viral_contigs.fasta"
    : > "$combined"

    seqkit replace -p "^" -r "${month}__virsorter__" \
        "${workdir}/virsorter2/final-viral-combined.fa" >> "$combined"

    seqkit replace -p "^" -r "${month}__vibrant__" \
        "${workdir}/vibrant/VIBRANT_"*/VIBRANT_phages_*/*.phages_combined.fna >> "$combined"

    seqkit replace -p "^" -r "${month}__genomad_virus__" \
        "${workdir}/genomad/"*_summary/*_virus.fna >> "$combined"
done

echo "Viral contig identification complete."
