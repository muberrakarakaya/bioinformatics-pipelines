# Salmon Quantification - Day 4

## Overview

Salmon (v2.8.0) with piscem index format was used to quantify
transcript abundance from 4 clean FASTQ pairs.

## Parameters

- `-l A` : auto-detect library type
- `-p 4` : 4 threads
- `--gcBias`  : correct for GC bias
- `--seqBias` : correct for sequence-specific bias
- `--validateMappings` : deprecated in Salmon 2.8 (only warning)

## Mapping Rates

| Sample     | Mapping rate | Fragments mapped |
|------------|-------------:|-----------------:|
| SRR1039508 |      95.32%  | 21,341,315 / 22,388,505 |
| SRR1039509 |      95.17%  | ~19.4M / 20.4M |
| SRR1039512 |      95.65%  | ~25.9M / 27.1M |
| SRR1039513 |      96.26%  | ~15.4M / 16.0M |

Expected for RNA-Seq: 70-90%. Our samples: 95.2-96.3% = EXCELLENT.

## Output Format

Each sample produced `quant.sf` (35 MB each) with 5 columns:

| Column | Meaning |
|--------|---------|
| Name | Transcript ID (GENCODE, with version) |
| Length | Transcript length in bp |
| EffectiveLength | Effective length after bias correction |
| TPM | Transcripts Per Million (normalized) |
| NumReads | Estimated read count (used by DESeq2) |

Rows: 252,835 transcripts per sample.

## Notable Observations

1. Selective alignment mode is default in Salmon 2.8.
2. Library format auto-detected by `-l A` = IU (inward, unstranded).
   Verified by lib_format_counts.json: ISF ~ ISR (~10.5M each),
   strand bias 0.4995 ( 0.5  unstranded).
3. High mapping rate (95%+) suggests:
   - Excellent reference (GENCODE v44)
   - Good sample preparation
   - Adequate trimming (Day 2)
4. Salmon 2.8 (piscem) index is only 627 MB (vs ~4 GB old).
5. Runtime: ~3 minutes per sample (vs STAR ~30 min).

## Why Salmon?

| Aspect | STAR + featureCounts | Salmon 2.8 |
|--------|---------------------:|-----------:|
| RAM per sample | ~10 GB | ~2 GB |
| Time per sample | ~30 min | ~3 min |
| Index size | ~30 GB | 627 MB |
| Intermediate output | BAM (~5 GB) | RAD (~20 MB) |

## Next Step

- Day 5: import quant.sf files with tximport  gene-level
  count matrix, ready for DESeq2
