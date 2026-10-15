# tximport - Day 5

## Overview

tximport (v1.38.2) imported 4 Salmon quant.sf files into a
gene-level count matrix ready for DESeq2.

## Input

- 4 Salmon quant.sf files (35 MB each)
- tx2gene.csv: 252,835 transcript  gene mappings
- GENCODE v44 reference

## Parameters

- type = "salmon"
- tx2gene = tx2gene
- ignoreTxVersion = TRUE
- countsFromAbundance = "no"  (recommended for DESeq2)

## Output

### txi object (data/processed/txi.rds, 2.9 MB)

R list with 3 matrices:
- counts    : gene-level estimated counts (62,700  4)
- abundance : TPM values (62,700  4)
- length    : average transcript lengths (62,700  4)

### CSV files

- count_matrix.csv : 62,700 genes  4 samples (~5 MB)
- tpm_matrix.csv   : TPM values

## Summary

- Total genes: 62,700
- Zero-count genes: 28,013 (~45%)
- Expressed genes: ~34,700
- Total counts per sample: 15.4M  25.9M

## Why gene-level?

Salmon quantifies 252,835 transcripts. DESeq2 works with genes.
tximport sums isoforms per gene while preserving bias correction.

## Why ignoreTxVersion = TRUE?

quant.sf has versions (ENST00000456328.2)
tx2gene has no versions (ENST00000456328)
This flag strips versions before matching.

## Next step

- Day 6: DESeq2 differential expression
