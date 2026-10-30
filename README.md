# Bioinformatics Pipelines Portfolio

A comprehensive collection of **five reproducible bioinformatics pipelines** covering transcriptomics, single-cell analysis, genomics, mitochondrial genetics, and epigenomics.

**Status:** Complete — All 5 modules finished

## Modules Overview

| # | Module | Type | Description | Status |
|---|--------|------|-------------|--------|
| 01 | [Bulk RNA-seq](01-bulk-rnaseq/) | Transcriptomics | Airway smooth muscle + dexamethasone (GSE52778). Salmon + DESeq2 + GO/KEGG. | Complete |
| 02 | [Single Cell RNA-seq](02-single-cell-rnaseq/) | Single Cell | PBMC 3k immune cells. Seurat QC, clustering, and cell type annotation. | Complete |
| 03 | [DNA Variant Analysis](03-dna-variant/) | Genomics | Human chr22 germline variant calling. BWA + bcftools. | Complete |
| 04 | [mtDNA Variant Analysis](04-mtdna-variant/) | Mitochondrial | Heteroplasmy detection in mitochondrial DNA. VAF calculation. | Complete |
| 05 | [ChIP-seq Analysis](05-chipseq/) | Epigenomics | H3K4me3 active promoters in K562. Bowtie2 + MACS3 + deepTools. | Complete |

## Why This Portfolio?

This repository demonstrates hands-on experience with **five different omics technologies**, each addressing a distinct biological question:

1. **Bulk RNA-seq** — What genes change between conditions?
2. **Single Cell RNA-seq** — What cell types exist in a heterogeneous sample?
3. **DNA Variant** — What genetic mutations does an individual carry?
4. **mtDNA Variant** — How much mitochondrial heteroplasmy is present?
5. **ChIP-seq** — Where do transcription factors or histone marks bind?

Together, they cover the **central dogma** (DNA to RNA to Protein to Function) from a systems biology perspective.

## Key Achievements

- **5 complete pipelines** — from raw data to biological interpretation
- **Reproducible** — `renv.lock`, conda environments, versioned scripts
- **Low-resource** — all modules run on a laptop with less than 8 GB RAM
- **Documented** — detailed README, notes, and figures for each module
- **Validated** — top findings reproduce published literature (e.g., CRISPLD2 in asthma)

## Repository Structure

<pre><code>
bioinformatics-pipelines/
├── README.md                    # This file
├── LICENSE                      # MIT License
├── CITATION.cff                 # Citation metadata
├── .gitignore
│
├── 01-bulk-rnaseq/              # Bulk transcriptomics
│   ├── README.md
│   ├── scripts/                 # 9 scripts (setup to enrichment)
│   ├── results/                 # PCA, volcano, heatmap, GO plots
│   ├── notes/                   # Interpretation documents
│   └── renv.lock                # R package versions
│
├── 02-single-cell-rnaseq/       # Single cell analysis
│   ├── README.md
│   ├── scripts/                 # 6 scripts (QC to annotation)
│   ├── results/                 # UMAP, dotplot, marker tables
│   └── notes/
│
├── 03-dna-variant/              # Germline variant calling
│   ├── README.md
│   ├── scripts/                 # 2 scripts (align, call)
│   └── results/                 # VCF, variant statistics
│
├── 04-mtdna-variant/            # Mitochondrial heteroplasmy
│   ├── README.md
│   ├── scripts/                 # 3 scripts (align, call, plot)
│   └── results/                 # VAF plot, variant tables
│
└── 05-chipseq/                  # Epigenomics
    ├── README.md
    ├── scripts/                 # 3 scripts (align, call, visualize)
    └── results/                 # Peaks, heatmap, profile
</code></pre>

## Global Prerequisites

- **OS:** macOS / Linux
- **R:** >= 4.5
- **Conda:** Miniforge / Miniconda
- **Disk:** ~30 GB free (for reference genomes and BAMs)
- **RAM:** 8 GB minimum (all modules tested on 8 GB MacBook)

## Quick Start

Each module is self-contained. Choose one and follow its README:

<pre><code>
# Example: Bulk RNA-seq
cd 01-bulk-rnaseq
cat README.md          # Full instructions
bash scripts/00_setup.sh
</code></pre>

## Scientific Highlights

### Bulk RNA-seq
- **572 DE genes** in airway smooth muscle after dexamethasone treatment
- **CRISPLD2** validated as top target (matches Himes et al. 2014)
- **ECM remodeling** signature (extracellular matrix organization)

### Single Cell RNA-seq
- **~2,600 cells** after QC filtering
- **9 clusters** mapped to 8 annotated cell types (CD4 T, CD8 T, B, NK, Monocytes, DC, Platelets)
- Clean separation of immune populations in UMAP

### DNA Variant
- **16,342 variants** on chr22 (16,148 SNPs, 194 indels)
- 61.92% mapping rate (expected for single-chromosome analysis)

### mtDNA Variant
- **36 variants** in mitochondrial genome
- **Heteroplasmy (VAF)** ranging from 1% to 78%
- Notable haplogroup markers at positions 263, 750, 1438

### ChIP-seq
- **Strong H3K4me3** enrichment at transcription start sites
- Clean TSS-centered heatmap and profile
- Validates the canonical active-promoter signature

## Tools Used

| Category | Tools |
|----------|-------|
| **Alignment** | Salmon (RNA-seq), Bowtie2 (ChIP-seq), BWA (DNA) |
| **Quantification** | tximport, featureCounts, MACS3 |
| **Differential Analysis** | DESeq2, apeglm, Seurat |
| **Enrichment** | clusterProfiler, org.Hs.eg.db |
| **Visualization** | ggplot2, pheatmap, deepTools, EnhancedVolcano |
| **Reproducibility** | conda, renv, Git |

## Datasets and References

- **GSE52778** — Himes BE, et al. (2014) RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene. *PLoS ONE* 9:e92446.
- **PBMC 3k** — 10x Genomics public dataset (https://support.10xgenomics.com/single-cell-gene-expression/datasets)
- **SRR8483574** — Human WGS reads from NCBI SRA
- **SRR6028118** — K562 H3K4me3 ChIP-seq from ENCODE

## Author

**Muberra Karakaya**
- GitHub: [muberrakarakaya](https://github.com/muberrakarakaya)
- ORCID: [0009-0009-8933-6697](https://orcid.org/0009-0009-8933-6697)

## License

MIT — free to use, modify, and distribute with attribution. See [LICENSE](LICENSE) for details.

## Acknowledgments

- **Himes et al. (2014)** — GSE52778 asthma dataset
- **10x Genomics** — PBMC 3k dataset
- **ENCODE Project** — ChIP-seq data (SRR6028118)
- **NCBI SRA** — Raw sequencing data
- **Bioconductor and Bioconda** communities — Open-source tools
- **Satija Lab** — Seurat framework
- **COMBINE Lab** — Salmon quantifier
- **Broad Institute** — GATK and bcftools ecosystem

## Citation

If you use this software or the results in your work, please cite:

<pre><code>
Karakaya, M. (2026). Bioinformatics Pipelines: Five Complete Omics Workflows
(Version v1.0.0) [Computer software].
https://github.com/muberrakarakaya/bioinformatics-pipelines
</code></pre>

A `CITATION.cff` file is included for automatic citation formatting on GitHub.
