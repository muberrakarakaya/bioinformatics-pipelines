# Bulk RNA-Seq  Airway Smooth Muscle

Complete, reproducible, low-RAM RNA-Seq pipeline: from raw FASTQ to differential expression and functional enrichment.

**Status:** Complete (7-day pipeline, October 9-15, 2026)

## Dataset

- GEO accession: GSE52778
- Study: Himes et al. (2014) PLoS ONE
- Organism: Homo sapiens
- Tissue: Airway smooth muscle cells (2 primary cell lines)
- Treatment: 1 uM dexamethasone, 18 hours
- Design: Paired treated vs. untreated

### Samples

| SRA Run    | Cell line | Condition |
|------------|-----------|-----------|
| SRR1039508 | N61311    | Control   |
| SRR1039509 | N61311    | Treated   |
| SRR1039512 | N052611   | Control   |
| SRR1039513 | N052611   | Treated   |

## Pipeline

FASTQ  FastQC  fastp  Salmon  tximport  DESeq2  GO/KEGG

Peak RAM: ~2.1 GB (vs. ~30 GB with STAR)
Alignment: None. Salmon is alignment-free.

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

1. Glucocorticoid response confirmed. Canonical GR targets in top DE list: FKBP5, TSC22D3 (GILZ), DUSP1 (MKP-1), ZBTB16.

2. CRISPLD2 validated: #10 by padj (LFC=+2.86), matching Himes et al. 2014.

3. ECM remodeling signature. Top GO BP term: "extracellular matrix organization" (COL1A1, COL4A1, LAMA2, POSTN, MMP15).

4. Vascular signaling: VEGFA, TGFB2 enriched in multiple GO terms.

5. Ossification/differentiation signal (ZBTB16, SOX9, GLI2, SMO, PPARG).

## Repository Structure

    01-bulk-rnaseq/
     README.md
     data/
        raw/                 # FASTQ + reference (gitignored)
        processed/           # txi.rds, dds.rds, resLFC.rds, clean/
     scripts/
        00_setup.sh
        01_download.sh
        02_qc.sh
        03_salmon_index.sh
        04_salmon_quant.sh
        05_tximport.R
        06_deseq2.R
        07_enrichment.R
        07b_summary.R
     results/
        qc/                  # FastQC, MultiQC, fastp reports
        salmon/              # quant.sf files
        tables/              # count matrix, DE results, GO/KEGG
        figures/             # PCA, volcano, heatmap, GO plots
     notes/                   # Interpretation documents
     renv.lock                # R package versions

## Requirements

- OS: macOS / Linux
- R: >= 4.5.2
- Conda: Miniforge / Miniconda
- Disk: ~12 GB during run
- RAM: 2.1 GB peak

## How to Run

```bash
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


The user's README hasn't been updated with the final version yet - it still shows the Day 1 version. And all the untracked files are ready to commit. Let me guide them through:
Update README to the final version
Add and commit everything
Push
Note that renv/ folder appears untracked as a directory, but inside it has a .gitignore that excludes library/. When we git add renv/, only the tracked files inside (.gitignore, activate.R, settings.json) should be added, not library/.

Let me keep this concise.
README eski srmde  final versiyonu yazalm

ki adm: README gncelle + commit + push.

1. README'yi gncelle

bash
cd ~/Desktop/bioinformatics-pipelines/01-bulk-rnaseq
nano README.md
nano aldnda: Ctrl+K tuuna art arda bas, tm satrlar sil. Sonra unu yaptr:

markdown
# Bulk RNA-Seq  Airway Smooth Muscle

Complete, reproducible, low-RAM RNA-Seq pipeline: from raw FASTQ to
differential expression and functional enrichment.

**Status:** Complete (7-day pipeline, October 9-15, 2026)

## Dataset

- GEO accession: GSE52778
- Study: Himes et al. (2014) PLoS ONE
- Organism: Homo sapiens
- Tissue: Airway smooth muscle cells (2 primary cell lines)
- Treatment: 1 uM dexamethasone, 18 hours
- Design: Paired treated vs. untreated

### Samples

| SRA Run    | Cell line | Condition |
|------------|-----------|-----------|
| SRR1039508 | N61311    | Control   |
| SRR1039509 | N61311    | Treated   |
| SRR1039512 | N052611   | Control   |
| SRR1039513 | N052611   | Treated   |

## Pipeline

FASTQ -> FastQC -> fastp -> Salmon -> tximport -> DESeq2 -> GO/KEGG

Peak RAM: ~2.1 GB (vs. ~30 GB with STAR)
Alignment: None. Salmon is alignment-free.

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

1. Glucocorticoid response confirmed. Canonical GR targets in top DE list:
   FKBP5, TSC22D3 (GILZ), DUSP1 (MKP-1), ZBTB16.

2. CRISPLD2 validated: #10 by padj (LFC=+2.86), matching Himes et al. 2014.

3. ECM remodeling signature. Top GO BP term:
   "extracellular matrix organization" (COL1A1, COL4A1, LAMA2, POSTN, MMP15).

4. Vascular signaling: VEGFA, TGFB2 enriched in multiple GO terms.

5. Ossification/differentiation signal (ZBTB16, SOX9, GLI2, SMO, PPARG).

## Repository Structure

    01-bulk-rnaseq/
     README.md
     data/
        raw/                 # FASTQ + reference (gitignored)
        processed/           # txi.rds, dds.rds, resLFC.rds, clean/
     scripts/
        00_setup.sh
        01_download.sh
        02_qc.sh
        03_salmon_index.sh
        04_salmon_quant.sh
        05_tximport.R
        06_deseq2.R
        07_enrichment.R
        07b_summary.R
     results/
        qc/                  # FastQC, MultiQC, fastp reports
        salmon/              # quant.sf files
        tables/              # count matrix, DE results, GO/KEGG
        figures/             # PCA, volcano, heatmap, GO plots
     notes/                   # Interpretation documents
     renv.lock                # R package versions

## Requirements

- OS: macOS / Linux
- R: >= 4.5.2
- Conda: Miniforge / Miniconda
- Disk: ~12 GB during run
- RAM: 2.1 GB peak

## How to Run

```bash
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
Figures

Figure	Description
pca.png	PC1: condition, PC2: cell line
volcano.png	328 up, 244 down
heatmap_top50.png	Top 50 DE genes (VST-scaled)
ma_plot.png	MA plot (apeglm-shrunk LFC)
go_dotplot.png	Top 20 GO BP terms
go_cnetplot.png	GO BP gene-concept network
kegg_dotplot.png	Top 15 KEGG pathways
Tools

Tool	Version	Purpose
sra-tools	3.4.1	SRA download
fastqc	0.13.0	Quality control
fastp	1.4.0	Trimming
multiqc	1.35	Report aggregation
salmon	2.8.0	Transcript quantification
tximport	1.38.2	Gene-level import
DESeq2	1.46.x	Differential expression
apeglm	1.30.x	LFC shrinkage
clusterProfiler	4.18.4	GO/KEGG enrichment
org.Hs.eg.db	3.22.0	Human annotation
References

Love MI, Huber W, Anders S. (2014) Moderated estimation of fold change
and dispersion for RNA-seq data with DESeq2. Genome Biology 15:550.
Patro R, et al. (2017) Salmon provides fast and bias-aware quantification
of transcript expression. Nature Methods 14:417.
Himes BE, et al. (2014) RNA-Seq transcriptome profiling identifies
CRISPLD2 as a glucocorticoid responsive gene. PLoS ONE 9:e92446.
Wu T, et al. (2021) clusterProfiler 4.0. The Innovation 2:100141.
License

MIT

text

Save: `Ctrl+O`, `Enter`, `Ctrl+X`.

---

## 2. Kontrol

```bash
head -10 README.md
echo "---"
tail -5 README.md
Status: Complete grmelisin.

3. Commit + push

bash
cd ~/Desktop/bioinformatics-pipelines

git add .gitignore
git add 01-bulk-rnaseq/README.md
git add 01-bulk-rnaseq/renv.lock
git add 01-bulk-rnaseq/.Rprofile
git add 01-bulk-rnaseq/renv/.gitignore
git add 01-bulk-rnaseq/renv/activate.R
git add 01-bulk-rnaseq/renv/settings.json
git add 01-bulk-rnaseq/notes/enrichment_interpretation.md
git add 01-bulk-rnaseq/scripts/07_enrichment.R
git add 01-bulk-rnaseq/scripts/07b_summary.R
git add 01-bulk-rnaseq/results/tables/enrichment_summary.txt
git add 01-bulk-rnaseq/results/tables/go_bp.csv
git add 01-bulk-rnaseq/results/tables/go_mf.csv
git add 01-bulk-rnaseq/results/tables/go_cc.csv
git add 01-bulk-rnaseq/results/tables/kegg.csv
git add 01-bulk-rnaseq/results/figures/go_dotplot.png
git add 01-bulk-rnaseq/results/figures/go_barplot.png
git add 01-bulk-rnaseq/results/figures/go_cnetplot.png
git add 01-bulk-rnaseq/results/figures/kegg_dotplot.png

git status

git commit -m "Day 7: GO/KEGG enrichment, renv lock, final README - project complete"

git push
Kontrol: git status ktsnda renv/library/ grnmemeli. Grnyorsa:

bash
git reset 01-bulk-rnaseq/renv/library/
git check-ignore -v 01-bulk-rnaseq/renv/library 2>/dev/null
4. Final dorulama

bash
git log --oneline -8
echo "---"
git status
echo "---"
du -sh .git
echo "---"
find 01-bulk-rnaseq/scripts/ -maxdepth 1 -type f | sort
echo "---"
df -h ~ | tail -1
5. Bana yaptr

bash
cd ~/Desktop/bioinformatics-pipelines
git log --oneline -8
echo "---"
git status
echo "---"
du -sh .git
echo "---"
ls -la 01-bulk-rnaseq/renv/
echo "---"
df -h ~ | tail -1
 Neden bu komutlar tek tek git add yapyoruz?

git add 01-bulk-rnaseq/ yaparsak, iindeki her ey eklenir:

renv/library/ (~200 MB)  istenmiyor
.DS_Store  istenmiyor
Byk referans dosyalar  istenmiyor
Tek tek eklemek daha gvenli. Ama bu kadar ok dosya varsa alternatif:

bash
# Sadece belirli klasrleri ekle
git add 01-bulk-rnaseq/renv.lock
git add 01-bulk-rnaseq/renv/.gitignore 01-bulk-rnaseq/renv/activate.R 01-bulk-rnaseq/renv/settings.json
git add 01-bulk-rnaseq/scripts/07*.R
git add 01-bulk-rnaseq/notes/enrichment_interpretation.md
git add 01-bulk-rnaseq/results/tables/go_*.csv 01-bulk-rnaseq/results/tables/kegg.csv
git add 01-bulk-rnaseq/results/tables/enrichment_summary.txt
git add 01-bulk-rnaseq/results/figures/go_*.png 01-bulk-rnaseq/results/figures/kegg_*.png
Bu daha ksa ve ayn sonucu verir. stediini kullan.
tek bir kopya eklinde readme yi yaz
User wants me to write the README as a single copy/paste block, probably without any of the surrounding explanation. Let me give them a clean, ready-to-use README.md content in one block.
README.md  tek para, kopyala-yaptr


bash
nano README.md
Ctrl+K ile tm satrlar sil, sonra aadaki bloun tamamn yaptr:

markdown
# Bulk RNA-Seq  Airway Smooth Muscle

Complete, reproducible, low-RAM RNA-Seq pipeline: from raw FASTQ to differential expression and functional enrichment.

**Status:** Complete (7-day pipeline, October 9-15, 2026)

## Dataset

- GEO accession: GSE52778
- Study: Himes et al. (2014) PLoS ONE
- Organism: Homo sapiens
- Tissue: Airway smooth muscle cells (2 primary cell lines)
- Treatment: 1 uM dexamethasone, 18 hours
- Design: Paired treated vs. untreated

### Samples

| SRA Run    | Cell line | Condition |
|------------|-----------|-----------|
| SRR1039508 | N61311    | Control   |
| SRR1039509 | N61311    | Treated   |
| SRR1039512 | N052611   | Control   |
| SRR1039513 | N052611   | Treated   |

## Pipeline

FASTQ  FastQC  fastp  Salmon  tximport  DESeq2  GO/KEGG

Peak RAM: ~2.1 GB (vs. ~30 GB with STAR)
Alignment: None. Salmon is alignment-free.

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

1. Glucocorticoid response confirmed. Canonical GR targets in top DE list: FKBP5, TSC22D3 (GILZ), DUSP1 (MKP-1), ZBTB16.

2. CRISPLD2 validated: #10 by padj (LFC=+2.86), matching Himes et al. 2014.

3. ECM remodeling signature. Top GO BP term: "extracellular matrix organization" (COL1A1, COL4A1, LAMA2, POSTN, MMP15).

4. Vascular signaling: VEGFA, TGFB2 enriched in multiple GO terms.

5. Ossification/differentiation signal (ZBTB16, SOX9, GLI2, SMO, PPARG).

## Repository Structure

    01-bulk-rnaseq/
     README.md
     data/
        raw/                 # FASTQ + reference (gitignored)
        processed/           # txi.rds, dds.rds, resLFC.rds, clean/
     scripts/
        00_setup.sh
        01_download.sh
        02_qc.sh
        03_salmon_index.sh
        04_salmon_quant.sh
        05_tximport.R
        06_deseq2.R
        07_enrichment.R
        07b_summary.R
     results/
        qc/                  # FastQC, MultiQC, fastp reports
        salmon/              # quant.sf files
        tables/              # count matrix, DE results, GO/KEGG
        figures/             # PCA, volcano, heatmap, GO plots
     notes/                   # Interpretation documents
     renv.lock                # R package versions

## Requirements

- OS: macOS / Linux
- R: >= 4.5.2
- Conda: Miniforge / Miniconda
- Disk: ~12 GB during run
- RAM: 2.1 GB peak

## How to Run

```bash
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
Figures

Figure	Description
pca.png	PC1: condition, PC2: cell line
volcano.png	328 up, 244 down
heatmap_top50.png	Top 50 DE genes (VST-scaled)
ma_plot.png	MA plot (apeglm-shrunk LFC)
go_dotplot.png	Top 20 GO BP terms
go_cnetplot.png	GO BP gene-concept network
kegg_dotplot.png	Top 15 KEGG pathways
Tools

Tool	Version	Purpose
sra-tools	3.4.1	SRA download
fastqc	0.13.0	Quality control
fastp	1.4.0	Trimming
multiqc	1.35	Report aggregation
salmon	2.8.0	Transcript quantification
tximport	1.38.2	Gene-level import
DESeq2	1.46.x	Differential expression
apeglm	1.30.x	LFC shrinkage
clusterProfiler	4.18.4	GO/KEGG enrichment
org.Hs.eg.db	3.22.0	Human annotation


## Reference

- Love MI, Huber W, Anders S. (2014) Moderated estimation of fold change and dispersion for RNA-seq data with DESeq2. Genome Biology.
- Patro R, et al. (2017) Salmon provides fast and bias-aware quantification of transcript expression. Nature Methods.
- Himes BE, et al. (2014) RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene. PLoS ONE. (GSE52778)
- Wu T, et al. (2021) clusterProfiler 4.0. The Innovation 2:100141.

## License

MIT
