suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
})

cat("=== Reading VCF via bcftools query ===\n")
# bcftools query: POS, REF, ALT, QUAL, INFO/DP, AD (per sample)
system("bcftools query -f '%POS\\t%REF\\t%ALT\\t%QUAL\\t%INFO/DP\\t[%AD]\\n' results/variants/mtdna_filtered_variants.vcf.gz > results/variants/mtdna_variants.tsv")

df <- read.delim("results/variants/mtdna_variants.tsv", header = FALSE,
                 col.names = c("POS", "REF", "ALT", "QUAL", "DP", "AD"))
cat("Variants read:", nrow(df), "\n")
print(head(df))

# Split AD into REF_COUNT and ALT_COUNT
ad_split <- strsplit(as.character(df$AD), ",")
df$REF_COUNT <- as.numeric(sapply(ad_split, function(x) x[1]))
df$ALT_COUNT <- as.numeric(sapply(ad_split, function(x) x[2]))
df$DEPTH     <- df$REF_COUNT + df$ALT_COUNT

# Calculate VAF
df$VAF <- (df$ALT_COUNT / df$DEPTH) * 100

# Filter: at least 10 reads depth and VAF >= 1%
df_filtered <- df %>% filter(DEPTH >= 10, VAF >= 1)

cat("\nTotal high-confidence heteroplasmic sites:", nrow(df_filtered), "\n")
print(df_filtered[, c("POS", "REF", "ALT", "DEPTH", "VAF")])

# Clinical status based on VAF
df_filtered$Status <- ifelse(df_filtered$VAF >= 10,
                             "Pathogenic (>=10%)", "Low-level (<10%)")

# Plot
p <- ggplot(df_filtered, aes(x = POS, y = VAF, color = Status)) +
  geom_point(alpha = 0.7, size = 3) +
  scale_color_manual(values = c("Pathogenic (>=10%)" = "#e74c3c",
                                 "Low-level (<10%)"    = "#3498db")) +
  theme_minimal() +
  geom_hline(yintercept = 10, linetype = "dashed", color = "red") +
  labs(
    title = "Mitochondrial DNA Heteroplasmy (VAF)",
    x = "Mitochondrial Genome Position (bp)",
    y = "Variant Allele Fraction (%)",
    color = "Clinical Status"
  ) +
  theme(legend.position = "right")

ggsave("results/figures/mtdna_heteroplasmy_plot.png", p,
       width = 10, height = 6, dpi = 150)
cat("\nSaved: results/figures/mtdna_heteroplasmy_plot.png\n")
