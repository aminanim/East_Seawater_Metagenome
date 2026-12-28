#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Read-level taxonomic classification against the NCBI nt database, followed by
# species-level abundance re-estimation with Bracken.
#
# Input   trimmed_reads/<SRR>_R{1,2}_paired.fq.gz
# Output  taxonomic_profiling/<month>_report.txt         Kraken2 report
#         taxonomic_profiling/<month>_bracken_species.txt Bracken species table
#
# Resources: the nt database is loaded with --memory-mapping, which trades RAM
# for I/O. Expect several hundred GB of database on fast storage.
# ---------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../config.sh"
THREADS=$(resolve_threads "${1:-}")

mkdir -p "$KRAKEN_DIR"

for month in "${MONTHS[@]}"; do
    r1=$(trimmed_r1 "$month")
    r2=$(trimmed_r2 "$month")
    echo "[$(date +%T)] Kraken2: ${month}"

    kraken2 \
        --db "$KRAKEN_DB" \
        --memory-mapping \
        --threads "$THREADS" \
        --paired \
        --gzip-compressed \
        --report "${KRAKEN_DIR}/${month}_report.txt" \
        --output "${KRAKEN_DIR}/${month}_output.txt" \
        "$r1" "$r2"

    echo "[$(date +%T)] Bracken: ${month}"
    bracken \
        -d "$KRAKEN_DB" \
        -i "${KRAKEN_DIR}/${month}_report.txt" \
        -o "${KRAKEN_DIR}/${month}_bracken_species.txt" \
        -w "${KRAKEN_DIR}/${month}_bracken_species.report" \
        -r 150 \
        -l S \
        -t "$THREADS"
done

echo "Taxonomic classification complete."
