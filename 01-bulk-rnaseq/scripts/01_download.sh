#!/bin/bash
# 01_download.sh - Download FASTQ files from SRA
# GSE52778 / Airway smooth muscle (dexamethasone)

set -euo pipefail

mkdir -p data/raw/fastq
cd data/raw/fastq

SAMPLES=(SRR1039508 SRR1039509 SRR1039512 SRR1039513)

for srr in "${SAMPLES[@]}"; do
  echo "Downloading: $srr"
  fasterq-dump "$srr" --split-files --progress

  echo "Compressing: $srr"
  gzip "${srr}_1.fastq" "${srr}_2.fastq"

  echo "Done: $srr"
done

echo ""
echo "All samples downloaded:"
ls -lh *.fastq.gz
