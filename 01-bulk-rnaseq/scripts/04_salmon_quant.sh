#!/bin/bash
# 04_salmon_quant.sh - Salmon transcript quantification
# Day 4 - October 12, 2026

set -euo pipefail

INDEX="data/raw/reference/salmon_index"
CLEAN_DIR="data/processed/clean"
OUT_DIR="results/salmon"
THREADS=4

mkdir -p "${OUT_DIR}"

SAMPLES=(SRR1039508 SRR1039509 SRR1039512 SRR1039513)

for srr in "${SAMPLES[@]}"; do
  echo "=========================================="
  echo "=== Salmon quant: $srr ==="
  echo "=========================================="

  if [ -f "${OUT_DIR}/${srr}/quant.sf" ]; then
    echo "Already done, skipping: ${srr}"
    continue
  fi

  salmon quant \
    -i "${INDEX}" \
    -l A \
    -1 "${CLEAN_DIR}/${srr}_1.clean.fastq.gz" \
    -2 "${CLEAN_DIR}/${srr}_2.clean.fastq.gz" \
    -p "${THREADS}" \
    --validateMappings \
    --gcBias \
    --seqBias \
    -o "${OUT_DIR}/${srr}"

  echo ""
  echo "--- Mapping rate: ${srr} ---"
  grep -oE '[0-9.]+%' "${OUT_DIR}/${srr}/logs/salmon_quant.log" \
    | tail -1 || echo "N/A"
  echo ""
done

echo ""
echo "=== MultiQC on Salmon output ==="
multiqc "${OUT_DIR}" \
        --outdir "${OUT_DIR}/multiqc" \
        --filename multiqc_salmon.html \
        --force

echo ""
echo "=== Summary ==="
for srr in "${SAMPLES[@]}"; do
  if [ -f "${OUT_DIR}/${srr}/quant.sf" ]; then
    n=$(wc -l < "${OUT_DIR}/${srr}/quant.sf")
    rate=$(grep -oE '[0-9.]+%' "${OUT_DIR}/${srr}/logs/salmon_quant.log" 2>/dev/null | tail -1 || echo "N/A")
    echo "${srr}: ${n} transcripts, mapping rate ${rate}"
  else
    echo "${srr}: MISSING quant.sf"
  fi
done

echo ""
echo "MultiQC: ${OUT_DIR}/multiqc/multiqc_salmon.html"
