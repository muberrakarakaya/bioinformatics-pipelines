#!/bin/bash
set -euo pipefail

BAM_DIR="data/processed"
FIG_DIR="results/figures"
PEAKS_DIR="results/peaks"
SAMPLE="chip_h3k4me3"

mkdir -p "$FIG_DIR"

echo "=== Step 1: BAM -> BigWig (RPKM normalized) ==="
bamCoverage -b "${BAM_DIR}/chip.sorted.bam" -o "${FIG_DIR}/chip.bw" \
    --normalizeUsing RPKM -p 4 --binSize 25

echo ""
echo "=== Step 2: Prepare BED from peaks ==="
cut -f1,2,3 "${PEAKS_DIR}/${SAMPLE}_peaks.narrowPeak" > "${FIG_DIR}/peaks.bed"
echo "BED file peaks: $(wc -l < ${FIG_DIR}/peaks.bed)"

echo ""
echo "=== Step 3: Compute matrix around peak centers ==="
computeMatrix reference-point \
    -S "${FIG_DIR}/chip.bw" \
    -R "${FIG_DIR}/peaks.bed" \
    -b 2000 -a 2000 \
    -o "${FIG_DIR}/matrix.gz" \
    --skipZeros -p 4

echo ""
echo "=== Step 4: Generate heatmap ==="
plotHeatmap -m "${FIG_DIR}/matrix.gz" \
    -out "${FIG_DIR}/chip_heatmap.png" \
    --colorMap Reds \
    --whatToShow "heatmap and colorbar" \
    --plotTitle "H3K4me3 ChIP-seq Signal around Peaks"

echo ""
echo "=== Step 5: Generate profile plot ==="
plotProfile -m "${FIG_DIR}/matrix.gz" \
    -out "${FIG_DIR}/chip_profile.png" \
    --plotTitle "Average H3K4me3 Signal"

echo ""
echo "=== Done. Figures ==="
ls -lh "${FIG_DIR}"/*.png
