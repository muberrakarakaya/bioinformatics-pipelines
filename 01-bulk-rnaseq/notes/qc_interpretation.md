# QC Interpretation - Day 2

## Overview

This document explains what each QC tool does, why we use it, and how to
interpret the results for our Airway Smooth Muscle RNA-Seq dataset.

## Tools Used

### 1. FastQC (v0.13.0)

**What it is:**
FastQC is a quality control tool for high-throughput sequence data. It
reads raw FASTQ files and produces a per-file HTML report with ~12
quality modules (per-base quality, GC content, adapter content, etc.).

**Why we use it:**
Before any downstream analysis (trimming, alignment/quantification), we
need to know if the raw reads are usable. FastQC reveals:
- Base quality scores (Phred) along read positions
- Adapter contamination
- Overrepresented sequences
- GC bias
- Duplication levels

**Output per file:**
- `*_fastqc.html` : human-readable report
- `*_fastqc.zip`  : raw data (for MultiQC)

**How to read:**
- Green tick  = pass
- Yellow "!"   = warning (investigate)
- Red "X"      = fail (usually needs fixing)

### 2. MultiQC (v1.35)

**What it is:**
MultiQC aggregates bioinformatics reports (FastQC, fastp, Salmon, etc.)
into a single interactive HTML report. It scans a directory and finds
recognized output files automatically.

**Why we use it:**
- FastQC gives 8 separate reports (one per FASTQ file). MultiQC merges
  them into one view for easy comparison.
- Detects batch effects / outlier samples
- Saves time when you have 100+ samples

**Output:**
- `multiqc_report_raw.html`   : raw reads summary
- `multiqc_report_clean.html` : post-trimming summary

### 3. fastp (v1.4.0)

**What it is:**
fastp is an ultra-fast all-in-one FASTQ preprocessor. It performs:
- Adapter detection and removal (auto-detects Illumina adapters)
- Quality filtering (removes low-quality bases)
- Length filtering (drops very short reads)
- Duplication estimation
- Per-read quality trimming

**Why we use it:**
Raw reads contain:
- Adapter sequences (left over from library prep)
- Low-quality bases (sequencing errors)
- Very short reads (artifacts)

These confuse downstream tools (Salmon will map adapters to nothing).

**Key parameters we used:**
- `--detect_adapter_for_pe`     : auto-detect PE adapters
- `--qualified_quality_phred 20`: discard bases with Q < 20 (~1% error)
- `--length_required 30`        : drop reads shorter than 30 bp
- `--thread 4`                  : 4 CPU threads

**Output per sample:**
- `*_fastp.html` : human-readable report
- `*_fastp.json` : machine-readable stats

## Results Summary

### Input
- 4 samples x 2 files (R1, R2) = 8 FASTQ files
- Total raw size: ~8.6 GB
- Total raw reads: ~178 million pairs

### Per-sample quality (Q30)

| Sample     | Q30 raw | Q30 clean | Reads in | Reads out | Retention | Dup    |
|------------|--------:|----------:|---------:|----------:|----------:|-------:|
| SRR1039508 |  96.4%  |   97.2%   |  45.9 M  |   44.8 M  |   97.6%   |  7.1%  |
| SRR1039509 |  96.2%  |   97.2%   |  42.3 M  |   40.8 M  |   96.5%   |  6.7%  |
| SRR1039512 |  94.7%  |   95.9%   |  56.3 M  |   54.2 M  |   96.3%   | 11.8%  |
| SRR1039513 |  93.0%  |   94.7%   |  33.6 M  |   32.0 M  |   95.1%   |  7.4%  |

### Key numbers
- Mean Q30 improvement: ~1 percentage point
- Mean retention: ~96%
- Adapter-trimmed reads: 100K - 261K per sample
- Insert size peak: 95 bp (typical Illumina PE)
- Clean data size: ~10 GB

## Observations

1. All samples have high baseline quality (Q30 > 93% before trimming)
2. fastp improved Q30 by ~1 pp  expected since low-quality bases removed
3. Duplication rates 6.7 - 11.8%  normal for RNA-Seq (not PCR over-amplified)
4. No adapter dimers detected  good library preparation
5. Insert size peak 95 bp  matches typical Illumina TruSeq PE libraries
6. SRR1039513 had a warning about unmatched reads (~16K pack difference).
   fastp handled it automatically. Impact negligible (<0.1% of reads).

## Warnings to Note

- FastQC on SRR1039512_1.fastq.gz failed once with "Operation timed out".
  Re-ran with `--memory 500` and completed successfully. This is a known
  FastQC issue with large .gz files (Java decompression).

## Ready for Next Step

All 4 samples passed QC. Clean FASTQ files are in
`data/processed/clean/` and ready for Salmon quantification.

## Next Step
- Day 3: build Salmon transcriptome index from GENCODE v44
