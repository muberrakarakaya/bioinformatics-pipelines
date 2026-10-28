#!/bin/bash
set -euo pipefail

REF="data/raw/reference/hg38_chr21.fna"
READS_DIR="data/raw/reads"
BAM_DIR="data/processed"
SAMPLE="SRR6028118"

mkdir -p "$BAM_DIR"

echo "=== Step 1: Building Bowtie2 index for chr21 ==="
if [ ! -f "${REF}.1.bt2" ]; then
    bowtie2-build "$REF" "$REF" --threads 4
else
    echo "Bowtie2 index exists, skipping."
fi

echo ""
echo "=== Step 2: Aligning paired-end ChIP-seq reads ==="
bowtie2 -p 4 -x "$REF" \
    -1 "${READS_DIR}/${SAMPLE}_1.fastq.gz" \
    -2 "${READS_DIR}/${SAMPLE}_2.fastq.gz" \
    -S "${BAM_DIR}/chip.sam" 2> "${BAM_DIR}/chip_bowtie2.log"

echo ""
echo "=== Step 3: Sorting and indexing BAM ==="
samtools sort -@ 4 -o "${BAM_DIR}/chip.sorted.bam" "${BAM_DIR}/chip.sam"
samtools index "${BAM_DIR}/chip.sorted.bam"

echo ""
echo "=== Step 4: Alignment statistics ==="
samtools flagstat "${BAM_DIR}/chip.sorted.bam" | head -8

# Cleanup
rm -f "${BAM_DIR}/chip.sam"
