# DNA Variant Analysis: Human Chromosome 22

Complete, reproducible germline variant calling pipeline: from raw FASTQ to a filtered VCF file.

**Status:** Complete

## Dataset

- **Source:** NCBI SRA (SRR8483574)
- **Organism:** Homo sapiens
- **Reference:** Human Chromosome 22 (hg38)
- **Reads:** ~9.4 million paired-end reads (150 bp)

## Pipeline

FASTQ -> BWA-MEM (Alignment) -> Samtools (Sorting/Indexing) -> Bcftools (Variant Calling) -> VCF

- **Peak RAM:** ~3 GB
- **Alignment Rate:** 61.92% (Expected, as reads from other chromosomes were discarded)
- **Time:** ~15 minutes

## Results Summary

- **Total Variants:** 16,342
- **SNPs:** 16,148
- **Indels:** 194
- **Multiallelic Sites:** 209

## Repository Structure

<pre><code>
03-dna-variant/
├── README.md
├── data/
│   ├── raw/
│   │   ├── reference/       # human_chr22.fna (gitignored)
│   │   └── reads/           # SRR8483574 fastq files (gitignored)
│   └── processed/           # SRR8483574.sorted.bam (gitignored)
├── scripts/
│   ├── 01_align.sh          # BWA indexing and alignment
│   └── 02_variant_call.sh   # Bcftools mpileup, calling, and filtering
└── results/
    ├── variants/            # VCF files and statistics
    └── logs/                # Alignment logs
</code></pre>

## How to Run

<pre><code>
# 1. Download data (see scripts for URLs)
# 2. Run alignment
bash scripts/01_align.sh

# 3. Call and filter variants
bash scripts/02_variant_call.sh
</code></pre>

## Tools

- **BWA-MEM (0.7.19):** Fast and accurate read alignment.
- **Samtools (1.24):** BAM sorting, indexing, and flagstat.
- **Bcftools (1.24):** Variant calling (mpileup), filtering, and statistics.

## References

- Li H. (2013) Aligning sequence reads, clone sequences and assembly contigs with BWA-MEM. *arXiv*.
- Danecek P, et al. (2021) Twelve years of SAMtools and BCFtools. *GigaScience* 10:giab008.

## License

MIT
