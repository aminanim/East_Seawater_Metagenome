# Software and reference databases

Versions used for the published analysis. Taxonomy and annotation databases are
versioned by release or build date, because their contents change between
releases and the reported counts depend on them.

**Note on environments.** The analysis ran across several conda environments,
and a few general-purpose tools are present at different versions in more than
one of them. Where that is the case, the version listed is the one belonging to
the environment that ran the step in question:

| Tool | Versions present | Step and version used |
|---|---|---|
| seqkit | 2.13.0, 2.14.0 | contig prefixing for the gene catalog — 2.13.0; vOTU handling — 2.14.0 |
| SAMtools | 1.22.1, 1.23, 1.24 | gene-catalog read mapping — 1.22.1; MAG abundance — 1.24; vOTU clustering — 1.23 |
| BLAST+ | 2.16.0, 2.17.0 | VFDB and BacMet2 searches — 2.16.0 |

## Preprocessing and taxonomic profiling

| Tool | Version | Notes |
|---|---|---|
| Trimmomatic | 0.39 | `LEADING:20 TRAILING:20 SLIDINGWINDOW:4:20 MINLEN:50` |
| Kraken2 | 2.1.6 | |
| Bracken | 3.1 | read length 150, species level |
| KrakenTools | — | `combine_bracken_outputs.py`, `filter_bracken.out.py` |

| Database | Build |
|---|---|
| NCBI nt (Kraken2) | 30 May 2024 |

## Assembly

| Tool | Version | Notes |
|---|---|---|
| metaSPAdes (SPAdes) | 4.2.0 | one assembly per month |
| MEGAHIT | 1.2.9 | co-assembly of all twelve samples, `--presets meta-sensitive` |
| seqkit | 2.13.0 / 2.14.0 | contig header prefixing (see note on environments) |

## MAGs

| Tool | Version | Notes |
|---|---|---|
| SemiBin2 | 2.2.0 | `--environment ocean` |
| MetaWRAP | 1.3.1 | binning module |
| MetaBAT2 | 2.12.1 | via MetaWRAP |
| MaxBin2 | 2.2.6 | via MetaWRAP |
| CONCOCT | 1.0.0 | via MetaWRAP |
| DAS Tool | 1.1.7 | bin refinement |
| CheckM2 | 1.1.0 | completeness and contamination |
| dRep | 3.6.2 | `--S_algorithm fastANI -sa 0.95` |
| GTDB-Tk | 2.4.0 | `classify_wf`; `de_novo_wf` for the iPHoP database |
| barrnap | 0.9 | |
| tRNAscan-SE | 2.0.12 | |
| CoverM | 0.7.0 | |
| Bowtie2 | 2.5.5 | |
| DIAMOND | 2.2.1 | VFDB and BacMet2 searches against the MAG proteomes, `--very-sensitive` |
| RGI | 6.0.4 | against CARD |
| dbCAN (`run_dbcan`) | 5.2.9 | `--methods diamond,hmm,dbCANsub`, MAG proteomes only |
| eggNOG-mapper | 2.1.13 | |
| Prodigal | 2.6.3 | `-p single` on each MAG |
| minimap2 | bundled with CoverM | `minimap2-sr`, the mapper used for MAG abundance |
| SAMtools | 1.24 | |

| Database | Release |
|---|---|
| GTDB | R232 |
| CheckM2 | uniref100.KO.1 |
| BacMet2 | 2.0, experimentally confirmed set |
| CARD | as loaded by RGI 6.0.4 |
| VFDB | full protein set |
| dbCAN | as distributed with run_dbcan 5.2.9 |
| eggNOG | as distributed with eggNOG-mapper 2.1.13 |

## vOTUs

| Tool | Version | Notes |
|---|---|---|
| VirSorter2 | 2.2.4 | `--min-length 1500`, five viral groups |
| VIBRANT | 1.2.1 | default parameters |
| geNomad | 1.12.0 | contig identification and vOTU taxonomy |
| CheckV | 1.0.3 | |
| Vclust | 1.3.1 | `--ani 0.95 --qcov 0.85` |
| iPHoP | 1.4.2 | host prediction, score ≥ 90 |
| BACPHLIP | 0.9.6 | |
| PhaTYP | 0.3.0 | |

| Database | Release |
|---|---|
| CheckV | v1.5 (10 Jan 2023) |
| geNomad | as distributed with geNomad 1.12.0 |
| iPHoP | Jun 2025 public, extended with the 208 MAGs |

## Gene and protein catalog

| Tool | Version | Notes |
|---|---|---|
| Prodigal | 2.6.3 | `-p meta` on the pooled contigs |
| MMseqs2 | 18.8cc5c | `linclust` |
| Bowtie2 | 2.5.5 | read mapping to the gene catalog |
| SAMtools | 1.22.1 | unique-read filtering, MAPQ ≥ 20 |
| CoverM | 0.7.0 | `--methods count tpm length covered_fraction` |
| eggNOG-mapper | 2.1.13 | functional annotation and the CAZy family assignments used for the catalog |
| DIAMOND | 2.2.1 | UniProt/TrEMBL search |
| BLAST+ (`blastp`) | 2.16.0 | VFDB and BacMet2 searches, `-task blastp-fast` |
| RGI | 6.0.4 | against CARD |

| Database | Release |
|---|---|
| UniProtKB/TrEMBL | downloaded 13 August 2026 |
| eggNOG | as distributed with eggNOG-mapper 2.1.13 |
| CARD | as loaded by RGI 6.0.4 |
| VFDB | full protein set |
| BacMet2 | 2.0, experimentally confirmed set |

## Statistics and figures

| Package | Version |
|---|---|
| R | 4.4.3 |
| vegan | 2.6-10 |
| rstatix | 0.7.2 |
| ggplot2 | 4.0.3 |
| DESeq2 | 1.46.0 |
