#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Redundancy is removed at two levels with MMseqs2 linclust, producing the two
# catalogs used downstream:
#
#   gene catalog     95% identity over 90% coverage  -> read mapping target
#   protein catalog  90% identity over 80% coverage  -> functional annotation
#
# Cluster mode 2 selects the longest sequence of each cluster as representative.
#
# Input   gene_catalog/prodigal/predicted_{genes.fna,proteins.faa}
# Output  gene_catalog/gene_catalog/nonredundant/genes_rep.fna
#         gene_catalog/protein_catalog/nonredundant/proteins_rep.faa
#         gene_catalog/protein_catalog/nonredundant/proteins_rep_no_stop.faa
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

PRODIGAL="${CATALOG_DIR}/prodigal"
GC="${CATALOG_DIR}/gene_catalog"
PC="${CATALOG_DIR}/protein_catalog"
mkdir -p "${GC}"/{mmseqs,nonredundant} "${PC}"/{mmseqs,nonredundant}

# ---- gene level: 95% identity, 90% coverage --------------------------------
echo "[$(date +%T)] MMseqs2 gene-level clustering"
mmseqs createdb "${PRODIGAL}/predicted_genes.fna" "${GC}/mmseqs/genes_db" --dbtype 2
mmseqs linclust "${GC}/mmseqs/genes_db" "${GC}/mmseqs/genes_clu" "${GC}/mmseqs/tmp" \
    --min-seq-id 0.95 -c 0.9 --cluster-mode 2 --alignment-mode 3 --threads "$THREADS"
mmseqs result2repseq "${GC}/mmseqs/genes_db" "${GC}/mmseqs/genes_clu" "${GC}/mmseqs/genes_rep_seq"
mmseqs result2flat "${GC}/mmseqs/genes_db" "${GC}/mmseqs/genes_db" \
    "${GC}/mmseqs/genes_rep_seq" "${GC}/nonredundant/genes_rep.fna" --use-fasta-header

# ---- protein level: 90% identity, 80% coverage -----------------------------
echo "[$(date +%T)] MMseqs2 protein-level clustering"
mmseqs createdb "${PRODIGAL}/predicted_proteins.faa" "${PC}/mmseqs/proteins_db" --dbtype 1
mmseqs linclust "${PC}/mmseqs/proteins_db" "${PC}/mmseqs/proteins_clu" "${PC}/mmseqs/tmp" \
    --min-seq-id 0.9 -c 0.8 --cluster-mode 2 --alignment-mode 3 --threads "$THREADS"
mmseqs result2repseq "${PC}/mmseqs/proteins_db" "${PC}/mmseqs/proteins_clu" "${PC}/mmseqs/proteins_rep_seq"
mmseqs result2flat "${PC}/mmseqs/proteins_db" "${PC}/mmseqs/proteins_db" \
    "${PC}/mmseqs/proteins_rep_seq" "${PC}/nonredundant/proteins_rep.faa" --use-fasta-header

# Prodigal writes a trailing '*' stop character that several annotation tools
# reject; strip it once here rather than in each annotation script.
sed 's/\*$//' "${PC}/nonredundant/proteins_rep.faa" \
    > "${PC}/nonredundant/proteins_rep_no_stop.faa"

# ---- cluster membership table, for the per-source statistics ---------------
mmseqs createtsv "${GC}/mmseqs/genes_db" "${GC}/mmseqs/genes_db" \
    "${GC}/mmseqs/genes_clu" "${GC}/mmseqs/genes_clu.tsv"

echo "Non-redundant genes:    $(grep -c '^>' "${GC}/nonredundant/genes_rep.fna")"
echo "Non-redundant proteins: $(grep -c '^>' "${PC}/nonredundant/proteins_rep.faa")"
