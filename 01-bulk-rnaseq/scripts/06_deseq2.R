# 06_deseq2.R - Differential expression with DESeq2
# Day 6 - October 14, 2026
# Input:  results/tables/count_matrix.csv
# Output: results/tables/deseq2_results.csv
#         results/tables/deseq2_annotated.csv
#         results/figures/*.png
#         data/processed/dds.rds
#         data/processed/resLFC.rds

suppressPackageStartupMessages({
  library(DESeq2)
  library(org.Hs.eg.db)
  library(apeglm)
  library(pheatmap)
  library(RColorBrewer)
  library(ggplot2)
  library(ggrepel)
})

set.seed(42)

tables_dir <- "results/tables"
fig_dir    <- "results/figures"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# --- Load counts ---
cat("=== Loading count matrix ===\n")
counts <- read.csv(file.path(tables_dir, "count_matrix.csv"),
                   row.names = 1, check.names = FALSE)
cat("counts dim:", paste(dim(counts), collapse = " x "), "\n")

# --- Sample metadata ---
samples <- c("SRR1039508", "SRR1039509", "SRR1039512", "SRR1039513")
coldata <- data.frame(
  row.names = samples,
  cell_line = factor(c("N61311", "N61311", "N052611", "N052611")),
  condition = factor(c("control", "treated", "control", "treated"),
                     levels = c("control", "treated"))
)
cat("\n=== Sample metadata ===\n")
print(coldata)

stopifnot(all(colnames(counts) == rownames(coldata)))

# --- Pre-filter ---
cat("\n=== Pre-filtering (rowSums >= 10 in >= 2 samples) ===\n")
keep <- rowSums(counts >= 10) >= 2
cat("Genes before:", nrow(counts), "\n")
cat("Genes after: ", sum(keep), "\n")
counts_filt <- counts[keep, ]

# --- Build DESeqDataSet ---
cat("\n=== Building DESeqDataSet ===\n")
dds <- DESeqDataSetFromMatrix(
  countData = round(counts_filt),
  colData   = coldata,
  design    = ~ cell_line + condition
)
cat("dds dim:", paste(dim(dds), collapse = " x "), "\n")

# --- Run DESeq ---
cat("\n=== Running DESeq (this takes ~5 min) ===\n")
dds <- DESeq(dds)

# --- Extract results ---
res <- results(dds, contrast = c("condition", "treated", "control"))
resOrdered <- res[order(res$padj), ]

cat("\n=== Results summary ===\n")
print(summary(res))

# --- Shrink LFC ---
cat("\n=== Shrinking LFC (apeglm) ===\n")
resLFC <- lfcShrink(dds, coef = "condition_treated_vs_control",
                    type = "apeglm")

# --- Write results CSV ---
res_df <- as.data.frame(resOrdered)
res_df <- cbind(gene_id = rownames(res_df), res_df)
write.csv(res_df, file.path(tables_dir, "deseq2_results.csv"),
          row.names = FALSE)

# --- Annotate ---
cat("\n=== Annotating with org.Hs.eg.db ===\n")
res_df$symbol <- mapIds(org.Hs.eg.db,
                        keys = sub("\\..*", "", res_df$gene_id),
                        column = "SYMBOL",
                        keytype = "ENSEMBL",
                        multiVals = "first")
res_df$entrez <- mapIds(org.Hs.eg.db,
                        keys = sub("\\..*", "", res_df$gene_id),
                        column = "ENTREZID",
                        keytype = "ENSEMBL",
                        multiVals = "first")

write.csv(res_df, file.path(tables_dir, "deseq2_annotated.csv"),
          row.names = FALSE)

# --- Save RDS ---
saveRDS(dds, "data/processed/dds.rds")
saveRDS(resLFC, "data/processed/resLFC.rds")

# --- PCA ---
cat("\n=== PCA plot ===\n")
vsd <- vst(dds, blind = FALSE)
pca_data <- plotPCA(vsd, intgroup = c("condition", "cell_line"),
                    returnData = TRUE)
pca_var <- round(100 * attr(pca_data, "percentVar"))

p_pca <- ggplot(pca_data, aes(x = PC1, y = PC2,
                              color = condition, shape = cell_line)) +
  geom_point(size = 4) +
  xlab(paste0("PC1: ", pca_var[1], "% variance")) +
  ylab(paste0("PC2: ", pca_var[2], "% variance")) +
  theme_minimal() +
  ggtitle("PCA - VST-transformed counts")
ggsave(file.path(fig_dir, "pca.png"), p_pca, width = 7, height = 5, dpi = 150)

# --- MA plot ---
cat("=== MA plot ===\n")
png(file.path(fig_dir, "ma_plot.png"), width = 800, height = 600)
plotMA(resLFC, ylim = c(-5, 5), main = "MA plot (apeglm-shrunk LFC)")
dev.off()

# --- Volcano ---
cat("=== Volcano plot ===\n")
volcano_df <- res_df
volcano_df$signif <- "NS"
volcano_df$signif[!is.na(volcano_df$padj) &
                  volcano_df$padj < 0.05 &
                  volcano_df$log2FoldChange >  1] <- "Up"
volcano_df$signif[!is.na(volcano_df$padj) &
                  volcano_df$padj < 0.05 &
                  volcano_df$log2FoldChange < -1] <- "Down"
volcano_df$signif <- factor(volcano_df$signif,
                            levels = c("Down", "NS", "Up"))

p_volcano <- ggplot(volcano_df,
                     aes(x = log2FoldChange,
                         y = -log10(padj),
                         color = signif)) +
  geom_point(alpha = 0.6, size = 1.2) +
  scale_color_manual(values = c("Down" = "#2166AC",
                                 "NS"   = "grey70",
                                 "Up"   = "#B2182B")) +
  theme_minimal() +
  xlab("log2 Fold Change (treated vs control)") +
  ylab("-log10 adjusted p-value") +
  ggtitle("Volcano plot") +
  geom_vline(xintercept = c(-1, 1), linetype = "dashed", alpha = 0.4) +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed", alpha = 0.4)

ggsave(file.path(fig_dir, "volcano.png"), p_volcano,
       width = 8, height = 6, dpi = 150)

# --- Heatmap top 50 ---
cat("=== Heatmap (top 50 by padj) ===\n")
top50_idx <- head(order(resOrdered$padj), 50)
top50_genes <- rownames(resOrdered)[top50_idx]

mat <- assay(vsd)[top50_genes, ]
mat <- t(scale(t(mat)))

annotation_col <- data.frame(
  condition = coldata$condition,
  cell_line = coldata$cell_line,
  row.names = rownames(coldata)
)

png(file.path(fig_dir, "heatmap_top50.png"), width = 900, height = 1100)
pheatmap(mat,
         annotation_col = annotation_col,
         cluster_rows = TRUE,
         cluster_cols = TRUE,
         show_rownames = TRUE,
         show_colnames = TRUE,
         fontsize_row = 6,
         main = "Top 50 DE genes (VST, scaled)",
         color = colorRampPalette(rev(brewer.pal(11, "RdBu")))(100))
dev.off()

# --- Summary ---
n_up   <- sum(volcano_df$signif == "Up",   na.rm = TRUE)
n_down <- sum(volcano_df$signif == "Down", na.rm = TRUE)
cat("\n=== DE genes (padj < 0.05, |LFC| > 1) ===\n")
cat("Up:  ", n_up, "\n")
cat("Down:", n_down, "\n")

cat("\n=== Top 10 genes by padj ===\n")
print(head(res_df[, c("gene_id", "symbol", "log2FoldChange",
                       "pvalue", "padj")], 10))

cat("\n=== Done ===\n")
