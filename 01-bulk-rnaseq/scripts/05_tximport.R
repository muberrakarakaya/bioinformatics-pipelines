# 05_tximport.R - Import Salmon quantifications
# Day 5 - October 13, 2026
# Input:  results/salmon/SRR*/quant.sf
#         data/raw/reference/tx2gene.csv
# Output: data/processed/txi.rds
#         results/tables/count_matrix.csv
#         results/tables/tximport_summary.txt

suppressPackageStartupMessages({
  library(tximport)
  library(readr)
  library(tibble)
})

# --- Paths ---
salmon_dir <- "results/salmon"
ref_dir    <- "data/raw/reference"
out_dir    <- "results/tables"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# --- Samples ---
samples <- c("SRR1039508", "SRR1039509", "SRR1039512", "SRR1039513")

# --- quant.sf files ---
files <- file.path(salmon_dir, samples, "quant.sf")
names(files) <- samples

cat("=== Input files ===\n")
print(files)
stopifnot(all(file.exists(files)))

# --- tx2gene ---
tx2gene <- read_csv(
  file.path(ref_dir, "tx2gene.csv"),
  col_types = cols(transcript_id = col_character(),
                   gene_id       = col_character())
)
cat("\n=== tx2gene ===\n")
cat("rows:", nrow(tx2gene), "\n")
print(head(tx2gene, 3))

# --- tximport ---
cat("\n=== Running tximport ===\n")
txi <- tximport(
  files,
  type          = "salmon",
  tx2gene       = tx2gene,
  ignoreTxVersion = TRUE,   # quant.sf has versions, tx2gene does not
  countsFromAbundance = "no"
)

cat("txi components:", paste(names(txi), collapse = ", "), "\n")
cat("counts dim:", paste(dim(txi$counts), collapse = " x "), "\n")
cat("abundance dim:", paste(dim(txi$abundance), collapse = " x "), "\n")

# --- Save txi object ---
saveRDS(txi, "data/processed/txi.rds")
cat("\nSaved: data/processed/txi.rds\n")

# --- Count matrix CSV ---
counts_df <- as.data.frame(txi$counts)
counts_df <- rownames_to_column(counts_df, var = "gene_id")

write_csv(counts_df, file.path(out_dir, "count_matrix.csv"))
cat("Saved: results/tables/count_matrix.csv\n")

# --- TPM matrix CSV (bonus) ---
tpm_df <- as.data.frame(txi$abundance)
tpm_df <- rownames_to_column(tpm_df, var = "gene_id")
write_csv(tpm_df, file.path(out_dir, "tpm_matrix.csv"))
cat("Saved: results/tables/tpm_matrix.csv\n")

# --- Summary ---
sink(file.path(out_dir, "tximport_summary.txt"))

cat("tximport Summary - Day 5\n")
cat("=========================\n\n")

cat("Input files (", length(files), "):\n", sep = "")
for (f in files) cat("  -", f, "\n")

cat("\ntx2gene mappings:", nrow(tx2gene), "\n")
cat("Transcripts in tx2gene:", length(unique(tx2gene$transcript_id)), "\n")
cat("Genes in tx2gene:", length(unique(tx2gene$gene_id)), "\n")

cat("\nGenes in count matrix:", nrow(txi$counts), "\n")
cat("Samples:", ncol(txi$counts), "\n\n")

cat("Total counts per sample:\n")
for (s in colnames(txi$counts)) {
  tot <- sum(txi$counts[, s])
  cat(sprintf("  %s: %.0f\n", s, tot))
}

cat("\nGenes with zero counts across all samples: ",
    sum(rowSums(txi$counts) == 0), "\n")

cat("\nCounts matrix head (first 5 genes, all samples):\n")
print(head(txi$counts, 5))

cat("\nCounts matrix summary:\n")
print(summary(txi$counts))

cat("\nSession info:\n")
print(sessionInfo())

sink()

cat("\nSummary written: results/tables/tximport_summary.txt\n")
cat("\n=== Done ===\n")
