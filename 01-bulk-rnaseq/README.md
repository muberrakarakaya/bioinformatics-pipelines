# Bulk RNA-Seq - Airway Smooth Muscle

Reproducible, low-RAM RNA-Seq pipeline: from raw FASTQ to differential expression and functional enrichment.

## Dataset

- GEO accession: GSE52778
- Organism: Homo sapiens
- Tissue: Airway smooth muscle cells (4 primary cell lines)
- Treatment: 1 uM dexamethasone, 18 hours
- Design: Paired treated vs. untreated

### Samples (SRA)

| Run        | Condition | Cell line |
|------------|-----------|-----------|
| SRR1039508 | Control   | N61311    |
| SRR1039509 | Treated   | N61311    |
| SRR1039512 | Control   | N052611   |
| SRR1039513 | Treated   | N052611   |

## Pipeline (Low-RAM)

FASTQ -> FastQC -> fastp -> Salmon -> tximport -> DESeq2 -> GO/KEGG

- Peak RAM: ~4 GB (vs. ~30 GB with STAR)
- Alignment: None. Salmon is alignment-free.

## Repository structure

01-bulk-rnaseq/
- README.md
- data/
  - raw/          : FASTQ (ignored by git)
  - processed/    : Clean FASTQ, tximport RDS
- scripts/
  - 00_setup.sh
  - 01_download.sh
  - 02_qc.sh
  - 03_salmon_index.sh
  - 04_salmon_quant.sh
  - 05_tximport.R
  - 06_deseq2.R
  - 07_enrichment.R
- results/
  - qc/
  - figures/
  - tables/
- notes/
  - interpretation.md

## Tools

- sra-tools : SRA download
- fastqc / multiqc : quality control
- fastp : adapter and quality trimming
- salmon : transcript quantification (alignment-free)
- tximport (R) : import Salmon to DESeq2
- DESeq2 (R) : differential expression
- clusterProfiler (R) : GO / KEGG enrichment

## Progress

| Day | Date   | Task                           | Status |
|:---:|:-------|:-------------------------------|:------:|
| 1   | Oct 9  | Setup + download FASTQ         | DONE   |
| 2   | Oct 10 | QC + fastp                     | TODO   |
| 3   | Oct 11 | Salmon index                   | TODO   |
| 4   | Oct 12 | Salmon quant                   | TODO   |
| 5   | Oct 13 | tximport count matrix          | TODO   |
| 6   | Oct 14 | DESeq2 differential expression | TODO   |
| 7   | Oct 15 | GO/KEGG enrichment + report    | TODO   |

## How to run

conda activate rnaseq

bash scripts/01_download.sh
bash scripts/02_qc.sh
bash scripts/03_salmon_index.sh
bash scripts/04_salmon_quant.sh
Rscript scripts/05_tximport.R
Rscript scripts/06_deseq2.R
Rscript scripts/07_enrichment.R

## Reference

- Love MI, Huber W, Anders S. (2014) Moderated estimation of fold change and dispersion for RNA-seq data with DESeq2. Genome Biology.
- Patro R, et al. (2017) Salmon provides fast and bias-aware quantification of transcript expression. Nature Methods.
- Himes BE, et al. (2014) RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene. PLoS ONE. (GSE52778)

## License

MIT
