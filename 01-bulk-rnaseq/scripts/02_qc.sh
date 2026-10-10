#!/bin/bash
# 02_qc.sh - Quality control and trimming
# Day 2 - October 10, 2026

set -euo pipefail

mkdir -p results/qc/before/fastqc results/qc/before/multiqc
mkdir -p results/qc/after/fastqc  results/qc/after/multiqc
mkdir -p results/qc/fastp
mkdir -p data/processed/clean

SAMPLES=(SRR1039508 SRR1039509 SRR1039512 SRR1039513)

# --- Step 1: FastQC on raw reads ---
echo "=== Step 1/5: FastQC on raw reads ==="
fastqc data/raw/fastq/*.fastq.gz \
        --outdir results/qc/before/fastqc/ \
        --threads 4

# --- Step 2: MultiQC on raw FastQC reports ---
echo "=== Step 2/5: MultiQC on raw reads ==="
multiqc results/qc/before/fastqc/ \
        --outdir results/qc/before/multiqc/ \
        --filename multiqc_report_raw.html \
        --force

# --- Step 3: fastp trimming ---
echo "=== Step 3/5: fastp trimming ==="
for srr in "${SAMPLES[@]}"; do
  echo "--- Trimming: $srr ---"
  fastp \
    -i data/raw/fastq/${srr}_1.fastq.gz \
    -I data/raw/fastq/${srr}_2.fastq.gz \
    -o data/processed/clean/${srr}_1.clean.fastq.gz \
    -O data/processed/clean/${srr}_2.clean.fastq.gz \
    --detect_adapter_for_pe \
    --qualified_quality_phred 20 \
    --length_required 30 \
    --thread 4 \
    --json results/qc/fastp/${srr}_fastp.json \
    --html results/qc/fastp/${srr}_fastp.html
done

# --- Step 4: FastQC on clean reads ---
echo "=== Step 4/5: FastQC on clean reads ==="
fastqc data/processed/clean/*.clean.fastq.gz \
        --outdir results/qc/after/fastqc/ \
        --threads 4

# --- Step 5: MultiQC on clean FastQC reports ---
echo "=== Step 5/5: MultiQC on clean reads ==="
multiqc results/qc/after/fastqc/ \
        --outdir results/qc/after/multiqc/ \
        --filename multiqc_report_clean.html \
        --force

echo ""
echo "=== Summary ==="
echo "Raw FASTQ files:   $(ls data/raw/fastq/*.fastq.gz 2>/dev/null | wc -l | tr -d ' ')"
echo "Clean FASTQ files: $(ls data/processed/clean/*.clean.fastq.gz 2>/dev/null | wc -l | tr -d ' ')"
echo "FastQC reports (raw):   $(ls results/qc/before/fastqc/*.html 2>/dev/null | wc -l | tr -d ' ')"
echo "FastQC reports (clean): $(ls results/qc/after/fastqc/*.html  2>/dev/null | wc -l | tr -d ' ')"
echo ""
echo "MultiQC (raw):   results/qc/before/multiqc/multiqc_report_raw.html"
echo "MultiQC (clean): results/qc/after/multiqc/multiqc_report_clean.html"
