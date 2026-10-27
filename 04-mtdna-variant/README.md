# Mitochondrial DNA Variant Analysis (mtDNA)

Complete pipeline for detecting and quantifying **heteroplasmy** in human mitochondrial DNA from whole-genome sequencing reads.

**Status:** Complete

## Dataset

- **Source:** NCBI SRA (SRR8483574) - reused from module 03
- **Organism:** Homo sapiens
- **Reference:** Revised Cambridge Reference Sequence (rCRS, 16,569 bp)
- **Alignment rate to chrM:** 4.51% (~424k reads out of 9.4M)

## Why mtDNA?

Unlike nuclear DNA, mitochondria are present in hundreds to thousands of copies per cell. A single cell can carry a mixture of wild-type and mutant mtDNA — a phenomenon called **heteroplasmy**. The **Variant Allele Fraction (VAF)** determines the clinical severity of mitochondrial diseases (MELAS, Leigh syndrome, etc.).

## Pipeline

FASTQ -> BWA-MEM (chrM) -> Samtools -> Bcftools (mpileup with AD,DP) -> VCF -> R (VAF calculation)

## Results Summary

- **Total variants called:** 36
- **SNPs:** 33
- **Indels:** 3
- **High-confidence heteroplasmic sites (DP>=10, VAF>=1%):** 10+

### Notable variants

| Position | Change | VAF | Interpretation |
|----------|--------|-----|----------------|
| 73       | A>G    | 60.6% | Possible haplogroup marker |
| 152      | T>C    | 54.2% | Heteroplasmic |
| 263      | A>G    | 78.4% | Classic H haplogroup marker |
| 750      | A>G    | 69.7% | H2 haplogroup marker |
| 1438     | A>G    | 71.1% | H haplogroup marker |
| 2617     | A>T,G  | Multi-allelic | Rare dual-heteroplasmy site |

## Repository Structure

<pre><code>
04-mtdna-variant/
├── README.md
├── data/
│   ├── raw/reference/mtdna_ref.fna (gitignored)
│   └── processed/SRR8483574_mtdna.sorted.bam (gitignored)
├── scripts/
│   ├── 01_align_mtdna.sh
│   ├── 02_call_mtdna_variants.sh
│   └── 03_plot_heteroplasmy.R
└── results/
    ├── variants/  (VCF, TSV, stats)
    └── figures/   (heteroplasmy plot)
</code></pre>

## Tools

- **BWA-MEM (0.7.19):** Alignment to rCRS reference
- **Samtools (1.24):** BAM manipulation
- **Bcftools (1.24):** Variant calling with AD/DP annotations
- **R + ggplot2:** VAF visualization

## Limitation

Multi-allelic sites (e.g., position 2617 with A>T,G) are only partially handled — the current script reports VAF for the first ALT allele only. For full multi-allelic decomposition, use `bcftools norm -m -` before plotting.

## References

- Andrews RM, et al. (1999) Reanalysis and revision of the Cambridge reference sequence for human mitochondrial DNA. *Nature Genetics* 23:147.
- Li H, Durbin R. (2009) Fast and accurate short read alignment with Burrows-Wheeler transform. *Bioinformatics* 25:1754-1760.

## License

MIT
