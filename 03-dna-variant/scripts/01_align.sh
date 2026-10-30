#!/bin/bash
# 01_align.sh - Human chr22 Indexing and Read Alignment

set -euo pipefail

REF="data/raw/reference/human_chr22.fna"
READS_DIR="data/raw/reads"
BAM_DIR="data/processed"
SAMPLE="SRR8483574"

mkdir -p "$BAM_DIR"

echo "=== Step 1: Building BWA index for Human chr22 ==="
if [ ! -f "${REF}.bwt" ]; then
    bwa index "$REF"
else
    echo "BWA index already exists, skipping."
fi

echo "=== Step 2: Aligning paired-end reads to chr22 ==="
# We use 4 threads (-t 4)
bwa mem -t 4 \
    -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
    "$REF" \
    "${READS_DIR}/${SAMPLE}_1.fastq.gz" \
    "${READS_DIR}/${SAMPLE}_2.fastq.gz" \
    2> "${BAM_DIR}/${SAMPLE}_bwa.log" | \
    samtools sort -@ 4 -o "${BAM_DIR}/${SAMPLE}.sorted.bam"

echo "=== Step 3: Indexing BAM file ==="
samtools index "${BAM_DIR}/${SAMPLE}.sorted.bam"

echo "=== Step 4: Alignment statistics ==="
samtools flagstat "${BAM_DIR}/${SAMPLE}.sorted.bam" > "${BAM_DIR}/${SAMPLE}_flagstat.txt"
cat "${BAM_DIR}/${SAMPLE}_flagstat.txt"
