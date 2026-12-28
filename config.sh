#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Shared configuration for the East Sea seasonal metagenome analysis.
#
# Every script in this repository sources this file. Edit the three variables
# under "Site configuration" to match your system; nothing else should need
# changing.
# ---------------------------------------------------------------------------

# ---- Site configuration ---------------------------------------------------

# Root of the analysis. All intermediate and output directories are created
# beneath it.
PROJECT_ROOT="${PROJECT_ROOT:-/path/to/seawater}"

# Root holding the reference databases (see docs/software_versions.md).
DB_ROOT="${DB_ROOT:-/path/to/databases}"

# Default thread count. Individual scripts accept an override as $1.
THREADS="${THREADS:-16}"

# ---- Derived paths --------------------------------------------------------

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SAMPLE_TABLE="${REPO_DIR}/docs/samples.tsv"

RAW_DIR="${PROJECT_ROOT}/raw_reads"             # downloaded FASTQ
TRIM_DIR="${PROJECT_ROOT}/trimmed_reads"        # 00_preprocessing output
KRAKEN_DIR="${PROJECT_ROOT}/taxonomic_profiling"
ASSEMBLY_DIR="${PROJECT_ROOT}/assemblies"
MAG_DIR="${PROJECT_ROOT}/mags"
VOTU_DIR="${PROJECT_ROOT}/votus"
CATALOG_DIR="${PROJECT_ROOT}/gene_catalog"

# ---- Reference databases --------------------------------------------------

KRAKEN_DB="${DB_ROOT}/kraken2/nt_2024_05_30"
GTDB_MASH_DB="${DB_ROOT}/gtdb/release232"
CHECKM2_DB="${DB_ROOT}/checkm2/uniref100.KO.1.dmnd"
CHECKV_DB="${DB_ROOT}/checkv/checkv-db-v1.5"
GENOMAD_DB="${DB_ROOT}/genomad/genomad_db"
IPHOP_DB="${DB_ROOT}/iphop/Jun_2025_pub_rw"
EGGNOG_DB="${DB_ROOT}/eggnog"
DBCAN_DB="${DB_ROOT}/dbCAN"
CARD_DB="${DB_ROOT}/card"
# The MAG-level and catalog-level searches use different tools, so both a
# DIAMOND and a BLAST+ build of VFDB and BacMet2 are required.
VFDB_DMND="${DB_ROOT}/vfdb/VFDB_full_pro_diamond.dmnd"    # MAG-level search
BACMET_DMND="${DB_ROOT}/bacmet/BacMet2_EXP_diamond.dmnd"  # MAG-level search
VFDB_BLAST_DB="${DB_ROOT}/vfdb/VFDB_full_pro"             # catalog, makeblastdb prefix
BACMET_BLAST_DB="${DB_ROOT}/bacmet/BacMet2_EXP_BLAST"     # catalog, makeblastdb prefix
UNIPROT_DMND="${DB_ROOT}/uniprot/uniprot_trembl.dmnd"     # diamond makedb output

# ---- Helpers --------------------------------------------------------------

# Twelve three-letter month codes in calendar order. Used by every per-month loop.
MONTHS=(jan feb mar apr may jun jul aug sep oct nov dec)

# Look a field up in docs/samples.tsv for a given month code.
#   sample_field <month> <column-name>
# e.g. sample_field jan srr  ->  SRR21474786
sample_field() {
    local month="$1" column="$2"
    awk -F'\t' -v m="$month" -v c="$column" '
        NR == 1 { for (i = 1; i <= NF; i++) if ($i == c) col = i; next }
        $1 == m { print $col; found = 1; exit }
        END { if (!found) { print "sample_field: no row for month " m > "/dev/stderr"; exit 1 } }
    ' "$SAMPLE_TABLE"
}

# Paths to the quality-filtered read pair for a month.
trimmed_r1() { echo "${TRIM_DIR}/$(sample_field "$1" srr)_R1_paired.fq.gz"; }
trimmed_r2() { echo "${TRIM_DIR}/$(sample_field "$1" srr)_R2_paired.fq.gz"; }

# Monthly metaSPAdes assembly.
monthly_contigs() { echo "${ASSEMBLY_DIR}/metaspades/$1/contigs.fasta"; }

# Resolve the thread count: first positional argument wins, else THREADS.
resolve_threads() { echo "${1:-$THREADS}"; }
