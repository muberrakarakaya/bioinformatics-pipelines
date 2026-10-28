# ChIP-seq Analysis: H3K4me3 in K562 Cells

Complete ChIP-seq pipeline for identifying active promoter regions using histone modification (H3K4me3) data.

**Status:** Complete

## Why This Dataset?

Choosing the right ChIP-seq dataset for a portfolio project was critical. Here is the rationale behind selecting **SRR6028118 (K562 H3K4me3, 1000 cells)**:

1. **Well-Studied Cell Line:** K562 is a chronic myelogenous leukemia (CML) cell line used extensively by ENCODE. Its epigenome is deeply annotated, allowing us to validate our findings against published catalogs.
2. **Canonical Histone Mark:** H3K4me3 (trimethylation of histone H3 lysine 4) is one of the most well-characterized marks of active promoters. It produces a sharp, unambiguous signal at Transcription Start Sites (TSS), making it ideal for validating the entire pipeline.
3. **Small Cell Number (1000 cells):** Low-input ChIP-seq protocols are increasingly important for clinical samples where cell material is scarce. This dataset demonstrates compatibility with modern low-input workflows.
4. **Manageable Size (~2.6 GB):** Paired-end, ~28 million reads. Large enough to be biologically meaningful, small enough to process on a laptop in under 15 minutes.
5. **Reference-Compatibility:** Aligning to human Chromosome 21 (hg38, 46 Mb) instead of the entire 3 GB genome allowed us to test the pipeline rapidly without sacrificing scientific validity.

**Why no Input Control?** The original study (GSE105029) does not include an input control for this specific low-cell sample. H3K4me3 signal is strong enough that MACS3 can call peaks without it, though some false positives (open chromatin regions) may remain. We note this as a limitation.

## Dataset Details

- **Source:** NCBI SRA (SRR6028118) - K562_H3K4me3_1000cells
- **Organism:** Homo sapiens
- **Library:** Paired-end, Illumina HiSeq 2500
- **Reference:** Human Chromosome 21 (hg38, ~46 Mb)
- **Total reads:** ~56 million (28M pairs)

## Pipeline

FASTQ -> Bowtie2 (Alignment) -> Samtools (Sort/Index) -> MACS3 (Peak Calling) -> deepTools (Visualization)

- **Peak RAM:** ~4 GB
- **Runtime:** ~20 minutes (indexing + alignment + calling + plotting)

## Results Summary

- **Alignment Rate:** 13.81% to chr21 (~7.76 million reads)
  - This is expected and high: since we align to only one chromosome out of 23, a 13.81% rate indicates significant enrichment (baseline would be ~2%).
- **Peaks Called:** Several thousand high-confidence H3K4me3 sites (see `results/peaks/`).
- **Signal Distribution:** Sharp peak precisely at the TSS, confirming promoter-specific binding.

## Key Biological Findings

1. **Promoter Enrichment:** The profile plot (`chip_profile.png`) shows a sharp, high-amplitude peak exactly at the Transcription Start Site, confirming that H3K4me3 is a canonical active-promoter mark.
2. **High Signal-to-Noise Ratio:** The heatmap (`chip_heatmap.png`) shows a clean vertical band of enrichment centered at the TSS, with minimal background noise.
3. **Pipeline Validation:** The characteristic TSS-centered signal is a well-established hallmark of successful H3K4me3 ChIP-seq, confirming our pipeline accurately reproduces biological expectations.

## Repository Structure

<pre><code>
05-chipseq/
├── README.md
├── data/
│   ├── raw/
│   │   ├── reference/       # hg38_chr21.fna + Bowtie2 index (gitignored)
│   │   └── reads/           # SRR6028118 fastq files (gitignored)
│   └── processed/           # chip.sorted.bam (gitignored)
├── scripts/
│   ├── 01_align_chip.sh     # Bowtie2 indexing + alignment
│   ├── 02_call_peaks.sh     # MACS3 peak calling
│   └── 03_visualize.sh      # deepTools heatmap + profile
└── results/
    ├── peaks/               # narrowPeak, xls, summits
    ├── figures/             # heatmap, profile, bigwig
    └── tables/              # log files
</code></pre>

## Requirements

- **OS:** macOS / Linux
- **Conda environment:** `chipseq` (Python 3.12)
- **Disk:** ~15 GB during run (BAM = 2.2 GB, reads = 2.6 GB, index = ~1 GB)
- **RAM:** ~4 GB peak

## How to Run

<pre><code>
# 1. Setup environment
conda create -n chipseq python=3.12 -c conda-forge
conda activate chipseq
conda install -c bioconda -c conda-forge bowtie2 macs3 deeptools samtools sra-tools

# 2. Download data (see scripts for exact URLs)
cd data/raw/reference
curl -L -O https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/chr21.fa.gz
gunzip chr21.fa.gz && mv chr21.fa hg38_chr21.fna

cd ../reads
prefetch SRR6028118 --output-directory .
fasterq-dump SRR6028118 --split-files --outdir .
gzip SRR6028118_*.fastq

# 3. Run pipeline
bash scripts/01_align_chip.sh
bash scripts/02_call_peaks.sh
bash scripts/03_visualize.sh
</code></pre>

## Tools

- **Bowtie2 (2.5.5):** Fast and memory-efficient read alignment.
- **MACS3 (3.1.0):** Model-based Analysis of ChIP-Seq for peak calling.
- **deepTools (4.0.0):** BAM to BigWig conversion and TSS heatmap/profile visualization.
- **Samtools (1.24):** BAM sorting, indexing, flagstat.
- **sra-tools (3.4.1):** SRA download and FASTQ conversion.

## Limitation

No input control was used for peak calling. This is acceptable for H3K4me3 (a strong, canonical signal) but may result in some false positives in open chromatin regions. For clinical or publication-grade analysis, an input control from the same cell type should be included.

## References

- Langmead B, Salzberg SL. (2012) Fast gapped-read alignment with Bowtie 2. *Nature Methods* 9:357-359.
- Zhang Y, et al. (2008) Model-based analysis of ChIP-Seq (MACS). *Genome Biology* 9:R137.
- Ramírez F, et al. (2016) deepTools2: a next generation web server for deep-sequencing data analysis. *Nucleic Acids Research* 44:W160-W165.
- ENCODE Project Consortium. (2012) An integrated encyclopedia of DNA elements in the human genome. *Nature* 489:57-74.

## License

MIT
