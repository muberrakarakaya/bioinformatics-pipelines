#!/bin/bash
# 02_variant_call.sh - Variant Calling with bcftools

set -euo pipefail

REF="data/raw/reference/human_chr22.fna"
BAM="data/processed/SRR8483574.sorted.bam"
VCF_DIR="results/variants"

mkdir -p "$VCF_DIR"

echo "=== Step 1: Calling variants (bcftools mpileup + call) ==="
# We increase max-depth to 1000 to handle potential high coverage
bcftools mpileup -f "$REF" -d 1000 "$BAM" -Ou | \
    bcftools call -mv -Oz -o "${VCF_DIR}/raw_variants.vcf.gz"

echo "=== Step 2: Indexing VCF ==="
bcftools index "${VCF_DIR}/raw_variants.vcf.gz"

echo "=== Step 3: Filtering low-quality variants ==="
# QUAL > 20 (99% confidence), DP > 10
bcftools filter -i 'QUAL>20 && INFO/DP>10' \
    "${VCF_DIR}/raw_variants.vcf.gz" \
    -Oz -o "${VCF_DIR}/filtered_variants.vcf.gz"

echo "=== Step 4: Variant statistics ==="
bcftools stats "${VCF_DIR}/filtered_variants.vcf.gz" > "${VCF_DIR}/variant_stats.txt"
grep "^SN" "${VCF_DIR}/variant_stats.txt"
