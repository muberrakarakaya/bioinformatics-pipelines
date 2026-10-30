#!/bin/bash
# 03_salmon_index.sh - Build Salmon transcriptome index
# Day 3 - October 11, 2026
# Reference: GENCODE v44 (human)
# Input:  none
# Output: data/raw/reference/salmon_index/
#         data/raw/reference/gencode.v44.transcripts.fa
#         data/raw/reference/gencode.v44.annotation.gtf
#         data/raw/reference/tx2gene.csv  (for Day 5)

set -euo pipefail

REF_DIR="data/raw/reference"
LOG_DIR="${REF_DIR}/salmon_index_logs"
mkdir -p "${REF_DIR}" "${LOG_DIR}"

GENCODE_BASE="https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_44"
TRANSCRIPTS_URL="${GENCODE_BASE}/gencode.v44.transcripts.fa.gz"
ANNOTATION_URL="${GENCODE_BASE}/gencode.v44.annotation.gtf.gz"

TRANSCRIPTS_GZ="${REF_DIR}/gencode.v44.transcripts.fa.gz"
ANNOTATION_GZ="${REF_DIR}/gencode.v44.annotation.gtf.gz"
TRANSCRIPTS_FA="${REF_DIR}/gencode.v44.transcripts.fa"
ANNOTATION_GTF="${REF_DIR}/gencode.v44.annotation.gtf"
INDEX_DIR="${REF_DIR}/salmon_index"
TX2GENE="${REF_DIR}/tx2gene.csv"

# --- Step 1: Download transcriptome FASTA ---
if [ ! -f "${TRANSCRIPTS_GZ}" ]; then
  echo "=== Step 1: Downloading GENCODE v44 transcripts ==="
  curl -L -o "${TRANSCRIPTS_GZ}" "${TRANSCRIPTS_URL}"
else
  echo "=== Step 1: transcripts.fa.gz already exists, skipping download ==="
fi

# --- Step 2: Download annotation GTF ---
if [ ! -f "${ANNOTATION_GZ}" ]; then
  echo "=== Step 2: Downloading GENCODE v44 annotation ==="
  curl -L -o "${ANNOTATION_GZ}" "${ANNOTATION_URL}"
else
  echo "=== Step 2: annotation.gtf.gz already exists, skipping download ==="
fi

# --- Step 3: Decompress FASTA ---
if [ ! -f "${TRANSCRIPTS_FA}" ]; then
  echo "=== Step 3: Decompressing transcripts FASTA ==="
  gunzip -k "${TRANSCRIPTS_GZ}"
fi

# --- Step 4: Build tx2gene from FASTA headers ---
# GENCODE transcript headers look like:
#   >ENST00000456328.2|ENSG00000223972.5|OTTHUMG...|...|DDX11L1-202|DDX11L1|...
# We extract: transcript_id, gene_id (both without version)
if [ ! -f "${TX2GENE}" ]; then
  echo "=== Step 4: Building tx2gene.csv from FASTA headers ==="
  echo "transcript_id,gene_id" > "${TX2GENE}"
  grep '^>' "${TRANSCRIPTS_FA}" \
    | awk -F'|' '{
        tx=$1; sub(/^>/, "", tx); sub(/\..*$/, "", tx);
        gid=$2; sub(/\..*$/, "", gid);
        print tx","gid
      }' \
    >> "${TX2GENE}"
  echo "tx2gene entries: $(($(wc -l < ${TX2GENE}) - 1))"
fi

# --- Step 5: Build Salmon index ---
if [ ! -f "${INDEX_DIR}/info.json" ]; then
  echo "=== Step 5: Building Salmon index (this takes ~15 min) ==="
  salmon index \
    -t "${TRANSCRIPTS_FA}" \
    -i "${INDEX_DIR}" \
    -k 31 \
    -p 4 \
    --keepDuplicates \
    2>&1 | tee "${LOG_DIR}/salmon_index.log"
else
  echo "=== Step 5: Salmon index already exists, skipping ==="
fi

# --- Summary ---
echo ""
echo "=== Summary ==="
echo "Transcripts FASTA : ${TRANSCRIPTS_FA}"
echo "Annotation GTF   : ${ANNOTATION_GZ}"
echo "Salmon index     : ${INDEX_DIR}"
echo "tx2gene          : ${TX2GENE}"
echo ""
echo "Index contents:"
ls -lh "${INDEX_DIR}/"
echo ""
echo "Transcripts in FASTA: $(grep -c '^>' ${TRANSCRIPTS_FA})"
echo "Index log:            ${LOG_DIR}/salmon_index.log"
