# East Sea Seasonal Metagenome Analysis

Analysis code for the reconstruction of a gene catalog (ESSGC), metagenome-assembled
genomes (MAGs) and viral operational taxonomic units (vOTUs) from twelve monthly
surface-seawater metagenomes of the East Sea (Sea of Japan).

> **Publication**
> *(citation to be added on acceptance)*

---

## Data

Raw paired-end reads were retrieved from the Korea BioData Station
(K-BDS, BioProject `PRJNA877782`). The twelve libraries are one surface sample
(10 m) per calendar month of 2009. Accessions and the month each one corresponds
to are listed in [`docs/samples.tsv`](docs/samples.tsv).

No sequence data are stored in this repository.

---

## Repository layout

Directories follow the order of the analysis. Quality-filtered reads feed the
monthly assemblies, which in turn feed four parallel branches.

```
.
├── config.sh                     Shared paths, thread counts and sample table loader
├── docs/
│   ├── samples.tsv               Month ↔ SRX/SRR accession ↔ season
│   └── software_versions.md      Version and database build of every tool
│
├── 00_preprocessing/             Quality filtering
├── 01_taxonomic_profiling/       Kraken2 / Bracken, rarefaction input
├── 02_assembly/                  metaSPAdes (per month) and MEGAHIT (co-assembly)
│
├── 03_mags/                      Binning → refinement → dereplication → annotation
├── 04_votus/                     Viral contig identification → clustering → annotation
├── 05_gene_catalog/              Contig pooling → ORFs → clustering → quantification
│
└── 06_downstream_analysis/       How the resulting tables were analysed in R
```

Scripts are numbered in execution order within each directory. A later branch
that consumes an earlier branch's output states this in its header; the only such
dependency is `04_votus/06_host_prediction_iphop.sh`, which requires the
dereplicated MAGs from `03_mags`.

---

## Running the pipeline

Every script sources `config.sh` and reads sample identifiers from
`docs/samples.tsv`, so no accession is hard-coded in a script body.

1. Edit `config.sh` and set `PROJECT_ROOT`, `DB_ROOT` and `THREADS` for your system.
2. Install the tools and reference databases listed in
   [`docs/software_versions.md`](docs/software_versions.md).
3. Run the scripts in directory and file order:

```bash
bash 00_preprocessing/01_quality_filtering.sh
bash 01_taxonomic_profiling/01_kraken2_bracken.sh
bash 02_assembly/01_metaspades_monthly.sh
...
```

Scripts loop over all twelve months. Most accept an optional thread count as the
first argument, overriding `THREADS` from `config.sh`:

```bash
bash 02_assembly/01_metaspades_monthly.sh 32
```

These are the commands as they were run, organised and de-duplicated. They are
not a workflow-manager pipeline and carry no job-scheduler directives; the
per-month loops are serial and several steps (co-assembly, GTDB-Tk de novo,
DIAMOND against UniProt/TrEMBL) require substantial memory and wall time.
Resource notes are given in the header of each script that needs them.

---

## Software

Tool versions and reference database builds are listed in
[`docs/software_versions.md`](docs/software_versions.md). Each entry gives the
version used for the published analysis; pinning these is necessary to reproduce
the reported counts, particularly for the taxonomy databases, whose contents
change between releases.

---

## Downstream analysis

The output of the pipeline is a set of count and annotation tables. How those
tables were analysed — rarefaction, alpha and beta diversity, PERMANOVA and the
DESeq2 seasonal testing — is documented in
[`06_downstream_analysis/README.md`](06_downstream_analysis/README.md),
including the choices that affect the reported values.

---

## License

Released under the MIT License — see [`LICENSE`](LICENSE).

---

## Contact

Please open an issue for questions about the code. Correspondence regarding the
study should be addressed to the corresponding author of the publication.
