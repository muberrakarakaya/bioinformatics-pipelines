#!/bin/bash
set -euo pipefail

REF="data/raw/reference/mtdna_ref.fna"
READS_DIR="../03-dna-variant/data/raw/reads" # Modül 3'teki veriyi kullanıyoruz
BAM_DIR="data/processed"
SAMPLE="SRR8483574"

mkdir -p "$BAM_DIR"

echo "=== Aligning reads to Mitochondrial Genome ==="
bwa mem -t 4 \
    -R "@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA" \
    "$REF" \
    "${READS_DIR}/${SAMPLE}_1.fastq.gz" \
    "${READS_DIR}/${SAMPLE}_2.fastq.gz" \
    2> "${BAM_DIR}/${SAMPLE}_mtdna_bwa.log" | \
    samtools sort -@ 4 -o "${BAM_DIR}/${SAMPLE}_mtdna.sorted.bam"

samtools index "${BAM_DIR}/${SAMPLE}_mtdna.sorted.bam"

echo "=== Alignment Statistics ==="
samtools flagstat "${BAM_DIR}/${SAMPLE}_mtdna.sorted.bam" > "${BAM_DIR}/${SAMPLE}_mtdna_flagstat.txt"
cat "${BAM_DIR}/${SAMPLE}_mtdna_flagstat.txt"
