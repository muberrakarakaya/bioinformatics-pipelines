# 06_plot_legend_umap.R - Re-plot UMAP with a side legend

suppressPackageStartupMessages({
  library(Seurat)
  library(ggplot2)
})

cat("=== Loading annotated object ===\n")
pbmc <- readRDS("data/processed/pbmc_annotated.rds")

cat("=== Generating UMAP with side legend ===\n")
# label = FALSE removes text from the plot
# We remove NoLegend() so the color guide appears on the right
p <- DimPlot(pbmc, reduction = "umap", label = FALSE) + 
     theme(legend.text = element_text(size = 10)) +
     ggtitle("PBMC 3k - Annotated UMAP")

png("results/figures/umap_annotated_legend.png", width = 1000, height = 700)
print(p)
dev.off()

cat("\nSaved to: results/figures/umap_annotated_legend.png\n")
