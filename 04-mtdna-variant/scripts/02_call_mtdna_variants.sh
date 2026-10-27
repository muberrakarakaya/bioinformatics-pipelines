#!/bin/bash
set -euo pipefail

REF="data/raw/reference/mtdna_ref.fna"
BAM="data/processed/SRR8483574_mtdna.sorted.bam"
VCF_DIR="results/variants"

mkdir -p "$VCF_DIR"

echo "=== Calling mtDNA variants ==="
bcftools mpileup -f "$REF" -a AD,DP --max-depth 10000 "$BAM" -Ou | \
    bcftools call -mv -Oz -o "${VCF_DIR}/mtdna_raw_variants.vcf.gz"

bcftools index "${VCF_DIR}/mtdna_raw_variants.vcf.gz"

echo "=== Filtering Variants ==="
bcftools filter -i 'QUAL>20 && INFO/DP>10' \
    "${VCF_DIR}/mtdna_raw_variants.vcf.gz" \
    -Oz -o "${VCF_DIR}/mtdna_filtered_variants.vcf.gz"

bcftools index "${VCF_DIR}/mtdna_filtered_variants.vcf.gz"

echo "=== Statistics ==="
bcftools stats "${VCF_DIR}/mtdna_filtered_variants.vcf.gz" > "${VCF_DIR}/mtdna_variant_stats.txt"
grep "^SN" "${VCF_DIR}/mtdna_variant_stats.txt"
