# Pipeline Tools Glossary

Quick reference: what each tool does and when we use it.

## Day 1 - Data Acquisition

### sra-tools (v3.4.1)
- **What:** NCBI toolkit to download raw sequencing data from SRA.
- **Used for:** `fasterq-dump` converts .sra archives to FASTQ files.
- **Why:** GEO only stores processed data; SRA has the raw reads.

### fastq-dump / fasterq-dump
- **What:** Converts SRA format to FASTQ.
- **fasterq-dump** is the modern version (multi-threaded, faster).
- **Output:** `{sample}_1.fastq`, `{sample}_2.fastq` (paired-end).

## Day 2 - Quality Control

### FastQC (v0.13.0)
- **What:** Per-file quality report.
- **Used for:** Detects adapters, low-quality bases, GC bias, overrepresented sequences.
- **Output:** HTML + ZIP per FASTQ file.
- **When:** Before and after trimming.

### MultiQC (v1.35)
- **What:** Aggregates many reports into one HTML.
- **Used for:** Compare samples side-by-side.
- **Input:** Any tool that outputs recognized formats (FastQC, fastp, Salmon, etc.).
- **When:** After running many samples through FastQC/fastp.

### fastp (v1.4.0)
- **What:** All-in-one FASTQ preprocessor (trim + filter + QC).
- **Used for:** Remove adapters and low-quality bases before quantification.
- **Advantages:** Faster than Trimmomatic, single binary, good HTML report.
- **When:** Between FastQC (raw) and Salmon.

## Day 3-4 - Quantification (upcoming)

### Salmon (v2.8.0)
- **What:** Alignment-free transcript quantifier.
- **Used for:** Estimate transcript abundance directly from FASTQ.
- **Why:** Uses less RAM (~4 GB) than STAR (~30 GB).
- **When:** After trimming, before DESeq2.

## Day 5 - Data Import (upcoming)

### tximport (R/Bioconductor)
- **What:** R package that imports Salmon/Kallisto output.
- **Used for:** Convert transcript-level estimates to gene-level counts.
- **Why:** DESeq2 requires gene-level count matrix.

## Day 6 - Differential Expression (upcoming)

### DESeq2 (R/Bioconductor)
- **What:** Statistical framework for RNA-Seq differential expression.
- **Used for:** Find genes that differ between treated vs control.
- **Output:** log2 fold changes, p-values, adjusted p-values.

### org.Hs.eg.db (R/Bioconductor)
- **What:** Human gene annotation database.
- **Used for:** Map Ensembl IDs to gene symbols, chromosome locations.

## Day 7 - Enrichment (upcoming)

### clusterProfiler (R/Bioconductor)
- **What:** Functional enrichment analysis.
- **Used for:** GO, KEGG pathway over-representation tests.
- **Input:** List of significant genes.

## File Naming Conventions

| Pattern | Meaning |
|---------|---------|
| `SRR1039508_1.fastq.gz` | Raw R1 (forward) |
| `SRR1039508_2.fastq.gz` | Raw R2 (reverse) |
| `SRR1039508_1.clean.fastq.gz` | Trimmed R1 |
| `SRR1039508_2.clean.fastq.gz` | Trimmed R2 |
| `SRR1039508_fastqc.html` | FastQC report (raw) |
| `SRR1039508_fastp.html` | fastp report |
| `SRR1039508/quant.sf` | Salmon output (Day 4) |

## Data Flow
SRA (.sra)
|
v fasterq-dump
FASTQ (raw) -----> FastQC -----> MultiQC (raw)
|
v fastp
FASTQ (clean) -----> FastQC -----> MultiQC (clean)
|
v Salmon quant (Day 4)
quant.sf
|
v tximport (Day 5)
count matrix
|
v DESeq2 (Day 6)
DE results
|
v clusterProfiler (Day 7)
GO/KEGG terms


## QC Metrics 

| Metric | Meaning | Good value |
|--------|---------|-----------|
| Q20 | Base quality 20 (1% error) | >95% |
| Q30 | Base quality 30 (0.1% error) | >85% |
| GC content | % of G+C bases | ~40-50% (human) |
| Duplication | % repeated reads | <20% |
| Adapter content | % reads with adapters | 0% after trimming |
| Insert size | Fragment length | 100-300 bp (RNA-seq) |
| Retention | % reads kept after fastp | >90% |
| Phred score | Quality encoding | Q30 = 99.9% accuracy |
