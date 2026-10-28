#!/bin/bash
set -euo pipefail

BAM_DIR="data/processed"
PEAKS_DIR="results/peaks"
SAMPLE="chip_h3k4me3"

mkdir -p "$PEAKS_DIR"

echo "=== Calling peaks with MACS3 (no input control) ==="
# -f BAMPE: paired-end mode
# -g 4.6e7: effective genome size for chr21 (~46 Mb)
# -q 0.01: stricter FDR (since no input)
# --nomodel --extsize 200: no shift model, extend to fragment size
macs3 callpeak \
    -t "${BAM_DIR}/chip.sorted.bam" \
    -f BAMPE \
    -g 4.6e7 \
    -n "${SAMPLE}" \
    --outdir "$PEAKS_DIR" \
    -q 0.01 \
    --nomodel \
    --extsize 200

echo ""
echo "=== Peak Statistics ==="
PEAK_COUNT=$(wc -l < "${PEAKS_DIR}/${SAMPLE}_peaks.narrowPeak" | tr -d ' ')
echo "Total peaks: ${PEAK_COUNT}"
echo ""
echo "=== Top 5 peaks (chr, start, end, fold, -log10q) ==="
head -5 "${PEAKS_DIR}/${SAMPLE}_peaks.narrowPeak" | cut -f1,2,3,7,9
