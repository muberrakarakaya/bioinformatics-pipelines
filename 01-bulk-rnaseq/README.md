# Bulk RNA-Seq: Airway Smooth Muscle

Complete, reproducible, low-RAM RNA-Seq pipeline: from raw FASTQ to differential expression and functional enrichment.

**Status:** Complete (7-day pipeline, October 9-15, 2026)

## Dataset

- **GEO accession:** GSE52778
- **Study:** Himes et al. (2014) PLoS ONE
- **Organism:** Homo sapiens
- **Tissue:** Airway smooth muscle cells (2 primary cell lines)
- **Treatment:** 1 uM dexamethasone, 18 hours
- **Design:** Paired treated vs. untreated

### Samples

| SRA Run    | Cell line | Condition |
|------------|-----------|-----------|
| SRR1039508 | N61311    | Control   |
| SRR1039509 | N61311    | Treated   |
| SRR1039512 | N052611   | Control   |
| SRR1039513 | N052611   | Treated   |

## Pipeline

FASTQ -> FastQC -> fastp -> Salmon -> tximport -> DESeq2 -> GO/KEGG

- **Peak RAM:** ~2.1 GB (vs. ~30 GB with STAR)
- **Alignment:** None. Salmon is alignment-free.

## Results Summary

| Step | Metric | Value |
|------|--------|-------|
| QC | Reads retained after trimming | ~96.5% |
| Quant | Mapping rate | 95.2 - 96.3% |
| Quant | Library type | IU (unstranded) |
| DGE | Genes after filtering | 17,348 |
| DGE | DE genes (padj<0.05, abs(LFC)>1) | 572 (328 up, 244 down) |
| DGE | Top gene | GPX3 (padj 2.6e-144) |
| Enrichment | GO BP terms | 205 |
| Enrichment | KEGG pathways | 19 |

## Key Biological Findings

1. **Glucocorticoid response confirmed:** Canonical GR targets in top DE list (FKBP5, TSC22D3/GILZ, DUSP1/MKP-1, ZBTB16).
2. **CRISPLD2 validated:** Ranked #10 by padj (LFC=+2.86), matching Himes et al. 2014.
3. **ECM remodeling signature:** Top GO BP term is "extracellular matrix organization" (COL1A1, COL4A1, LAMA2, POSTN, MMP15).
4. **Vascular signaling:** VEGFA, TGFB2 enriched in multiple GO terms.
5. **Ossification/differentiation signal:** (ZBTB16, SOX9, GLI2, SMO, PPARG).

## Repository Structure

<pre><code>
01-bulk-rnaseq/
├── README.md
├── data/
│   ├── raw/                 # FASTQ + reference (gitignored)
│   └── processed/           # txi.rds, dds.rds, resLFC.rds, clean/
├── scripts/
│   ├── 00_setup.sh
│   ├── 01_download.sh
│   ├── 02_qc.sh
│   ├── 03_salmon_index.sh
│   ├── 04_salmon_quant.sh
│   ├── 05_tximport.R
│   ├── 06_deseq2.R
│   ├── 07_enrichment.R
│   └── 07b_summary.R
├── results/
│   ├── qc/                  # FastQC, MultiQC, fastp reports
│   ├── salmon/              # quant.sf files
│   ├── tables/              # count matrix, DE results, GO/KEGG
│   └── figures/             # PCA, volcano, heatmap, GO plots
├── notes/                   # Interpretation documents
└── renv.lock                # R package versions
</code></pre>

## Requirements

- **OS:** macOS / Linux
- **R:** >= 4.5.2
- **Conda:** Miniforge / Miniconda
- **Disk:** ~12 GB during run
- **RAM:** 2.1 GB peak

## How to Run

<pre><code>
git clone https://github.com/muberrakarakaya/bioinformatics-pipelines.git
cd bioinformatics-pipelines/01-bulk-rnaseq

bash scripts/00_setup.sh
conda activate rnaseq

Rscript -e 'renv::restore()'

bash scripts/01_download.sh
bash scripts/02_qc.sh
bash scripts/03_salmon_index.sh
bash scripts/04_salmon_quant.sh
Rscript scripts/05_tximport.R
Rscript scripts/06_deseq2.R
Rscript scripts/07_enrichment.R
Rscript scripts/07b_summary.R
</code></pre>

## Figures

| Figure | Description |
|--------|-------------|
| pca.png | PC1: condition, PC2: cell line |
| volcano.png | 328 up, 244 down |
| heatmap_top50.png | Top 50 DE genes (VST-scaled) |
| ma_plot.png | MA plot (apeglm-shrunk LFC) |
| go_dotplot.png | Top 20 GO BP terms |
| go_cnetplot.png | GO BP gene-concept network |
| kegg_dotplot.png | Top 15 KEGG pathways |

## Tools

| Tool | Version | Purpose |
|------|---------|---------|
| sra-tools | 3.4.1 | SRA download |
| fastqc | 0.13.0 | Quality control |
| fastp | 1.4.0 | Trimming |
| multiqc | 1.35 | Report aggregation |
| salmon | 2.8.0 | Transcript quantification |
| tximport | 1.38.2 | Gene-level import |
| DESeq2 | 1.46.x | Differential expression |
| apeglm | 1.30.x | LFC shrinkage |
| clusterProfiler | 4.18.4 | GO/KEGG enrichment |
| org.Hs.eg.db | 3.22.0 | Human annotation |

## References

- Love MI, Huber W, Anders S. (2014) Moderated estimation of fold change and dispersion for RNA-seq data with DESeq2. *Genome Biology* 15:550.
- Patro R, et al. (2017) Salmon provides fast and bias-aware quantification of transcript expression. *Nature Methods* 14:417.
- Himes BE, et al. (2014) RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene. *PLoS ONE* 9:e92446.
- Wu T, et al. (2021) clusterProfiler 4.0. *The Innovation* 2:100141.

## License

MIT
