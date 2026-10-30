#!/bin/bash
# 00_setup.sh - Environment setup
# Usage: bash scripts/00_setup.sh

set -euo pipefail

echo "Creating conda environment..."
conda create -n rnaseq -c bioconda -c conda-forge \
  sra-tools fastqc fastp salmon multiqc -y

echo "Activating environment..."
eval "$(conda shell.bash hook)"
conda activate rnaseq

echo "Installed tools:"
which fasterq-dump
which salmon
which fastqc
which fastp
which multiqc

echo "Setup complete."
