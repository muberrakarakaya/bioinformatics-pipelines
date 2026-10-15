# 07_enrichment.R - GO/KEGG enrichment analysis
# Day 7 - October 15, 2026
# Input:  results/tables/deseq2_annotated.csv
# Output: results/tables/go_bp.csv, go_mf.csv, go_cc.csv, kegg.csv
#         results/figures/go_dotplot.png, go_cnetplot.png,
#                        kegg_dotplot.png, go_barplot.png

suppressPackageStartupMessages({
  library(clusterProfiler)
  library(enrichplot)
  library(org.Hs.eg.db)
  library(ggplot2)
})

set.seed(42)

tables_dir <- "results/tables"
fig_dir    <- "results/figures"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# --- Load DE results ---
cat("=== Loading DE results ===\n")
res <- read.csv(file.path(tables_dir, "deseq2_annotated.csv"),
                stringsAsFactors = FALSE)

cat("Total genes in result:", nrow(res), "\n")

# --- Define significant genes ---
sig <- res[!is.na(res$padj) &
           res$padj < 0.05 &
           abs(res$log2FoldChange) > 1, ]

cat("Significant (padj < 0.05, |LFC| > 1):", nrow(sig), "\n")
cat("  Up:  ", sum(sig$log2FoldChange > 0), "\n")
cat("  Down:", sum(sig$log2FoldChange < 0), "\n")

# --- Get Entrez IDs ---
entrez_all <- as.character(unique(res$entrez[!is.na(res$entrez)]))
entrez_sig <- as.character(unique(sig$entrez[!is.na(sig$entrez)]))

cat("\nEntrez IDs: sig =", length(entrez_sig),
    ", universe =", length(entrez_all), "\n")

# --- GO Enrichment ---
for (ont in c("BP", "MF", "CC")) {
  cat("\n=== GO", ont, "enrichment ===\n")
  ego <- enrichGO(
    gene          = entrez_sig,
    universe      = entrez_all,
    OrgDb         = org.Hs.eg.db,
    ont           = ont,
    pAdjustMethod = "BH",
    pvalueCutoff  = 0.05,
    qvalueCutoff  = 0.05,
    readable      = TRUE
  )
  ego <- tryCatch({
    simplify(ego, cutoff = 0.7, by = "p.adjust", select_fun = min)
  }, error = function(e) {
    cat("simplify failed, using unsimplified:", conditionMessage(e), "\n")
    ego
  })
  out <- paste0("go_", tolower(ont), ".csv")
  write.csv(as.data.frame(ego), file.path(tables_dir, out),
            row.names = FALSE)
  cat("Saved:", out, "- terms:", nrow(as.data.frame(ego)), "\n")
}

# --- KEGG Enrichment ---
cat("\n=== KEGG enrichment ===\n")
ekk <- enrichKEGG(
  gene          = entrez_sig,
  organism      = "hsa",
  universe      = entrez_all,
  pvalueCutoff  = 0.05,
  qvalueCutoff  = 0.05
)
ekk <- setReadable(ekk, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")

write.csv(as.data.frame(ekk), file.path(tables_dir, "kegg.csv"),
          row.names = FALSE)
cat("Saved: kegg.csv - pathways:", nrow(as.data.frame(ekk)), "\n")

# --- Figures ---

# GO BP dotplot
cat("\n=== GO BP dotplot ===\n")
ego_bp <- enrichGO(
  gene          = entrez_sig,
  universe      = entrez_all,
  OrgDb         = org.Hs.eg.db,
  ont           = "BP",
  pAdjustMethod = "BH",
  pvalueCutoff  = 0.05,
  qvalueCutoff  = 0.05,
  readable      = TRUE
)
ego_bp <- simplify(ego_bp, cutoff = 0.7, by = "p.adjust",
                    select_fun = min)

p_go <- dotplot(ego_bp, showCategory = 20,
                title = "GO Biological Process - Top 20")
ggsave(file.path(fig_dir, "go_dotplot.png"), p_go,
       width = 9, height = 8, dpi = 150)

# GO BP barplot
p_bar <- barplot(ego_bp, showCategory = 20,
                 title = "GO BP - Top 20 by p.adjust",
                 x = "Count")
ggsave(file.path(fig_dir, "go_barplot.png"), p_bar,
       width = 9, height = 8, dpi = 150)

# GO BP cnetplot (network) - simple API for newer enrichplot
cat("=== GO cnetplot ===\n")
p_cnet <- tryCatch({
  cnetplot(ego_bp, showCategory = 10)
}, error = function(e) {
  cat("cnetplot failed:", conditionMessage(e), "\n")
  NULL
})
if (!is.null(p_cnet)) {
  ggsave(file.path(fig_dir, "go_cnetplot.png"), p_cnet,
         width = 12, height = 10, dpi = 150)
}

# KEGG dotplot
if (nrow(as.data.frame(ekk)) > 0) {
  cat("=== KEGG dotplot ===\n")
  p_kegg <- dotplot(ekk, showCategory = 15,
                    title = "KEGG Pathways - Top 15")
  ggsave(file.path(fig_dir, "kegg_dotplot.png"), p_kegg,
         width = 9, height = 7, dpi = 150)
}

# --- Summary ---
cat("\n=== Summary ===\n")

summary_lines <- c(
  "Enrichment Summary - Day 7",
  "===========================",
  "",
  paste("Total genes (universe):", length(entrez_all)),
  paste("Significant genes     :", length(entrez_sig)),
  paste("Up genes              :", sum(sig$log2FoldChange > 0)),
  paste("Down genes            :", sum(sig$log2FoldChange < 0)),
  "",
  paste("GO BP terms:", nrow(as.data.frame(ego_bp))),
  paste("GO MF terms:", nrow(as.data.frame(ego_mf))),
  paste("GO CC terms:", nrow(as.data.frame(ego_cc))),
  paste("KEGG pathways:", nrow(as.data.frame(ekk))),
  ""
)

writeLines(summary_lines, file.path(tables_dir, "enrichment_summary.txt"))
cat("Summary: results/tables/enrichment_summary.txt\n")
