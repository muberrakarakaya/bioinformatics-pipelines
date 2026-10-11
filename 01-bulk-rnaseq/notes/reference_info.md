# Reference Genome and Transcriptome Info

## GENCODE v44 (Human)

- Release: 44 (2023)
- Species: Homo sapiens
- Assembly: GRCh38.p14
- Source: https://www.gencodegenes.org/human/release_44.html
- Download: https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_44/

## Files

| File | Size | Purpose |
|------|------|---------|
| gencode.v44.transcripts.fa.gz | ~50 MB | Compressed transcript sequences |
| gencode.v44.transcripts.fa | ~1.5 GB | Transcript sequences for Salmon index |
| gencode.v44.annotation.gtf.gz | ~50 MB | Gene/transcript annotation |
| tx2gene.csv | ~5 MB | Transcript-to-gene mapping (Day 5) |
| salmon_index/ | ~4 GB | Salmon k-mer index |

## Salmon index parameters

- k-mer size: 31 (default for reads >= 50 bp)
- threads: 4
- keepDuplicates: yes (retain duplicate transcripts)
- tool: salmon 2.8.0

## tx2gene.csv format
transcript_id,gene_id
ENST00000456328,ENSG00000223972
ENST00000450305,ENSG00000223972
...


Both IDs are stripped of version suffixes (`.2`, `.5`).

## Why GENCODE over RefSeq?

- Standard in European bioinformatics
- Well-annotated, high-quality
- Compatible with Ensembl tools (biomaRt, etc.)
- RefSeq is common in US clinical settings
- Either works for our purposes

## Why Salmon over STAR?

| Aspect | STAR | Salmon |
|--------|------|--------|
| Index RAM | ~30 GB | ~4 GB |
| Index size | ~30 GB | ~4 GB |
| Index time | 2-3 hours | 15 minutes |
| Alignment | Yes (BAM) | No |
| Speed | Fast (once indexed) | Very fast |
| Approach | Align reads to genome | Align to transcriptome |
| Standard since | 2013 | 2017+ |

For 8 GB RAM laptops, Salmon is the only practical choice for human data.

## Next step

- Day 4: `salmon quant` on 4 clean samples
