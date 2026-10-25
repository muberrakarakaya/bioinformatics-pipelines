# 02_qc.R - Quality Control and Filtering

suppressPackageStartupMessages({
  library(Seurat)
  library(patchwork)
  library(ggplot2)
})

cat("=== Loading raw Seurat object ===\n")
pbmc <- readRDS("data/processed/pbmc_raw.rds")

# 1. Calculate mitochondrial percentage
# "^MT-" matches all mitochondrial genes (e.g., MT-ND1)
cat("=== Calculating mitochondrial percentage ===\n")
pbmc[["percent.mt"]] <- PercentageFeatureSet(pbmc, pattern = "^MT-")

# 2. Visualize QC metrics before filtering (Violin Plots)
cat("=== Generating Violin Plots ===\n")
png("results/figures/qc_violin_before.png", width = 1000, height = 400)
vln_plot <- VlnPlot(
  pbmc, 
  features = c("nFeature_RNA", "nCount_RNA", "percent.mt"), 
  ncol = 3, 
  pt.size = 0.1
) & theme(plot.title = element_text(size = 14, face = "bold"))
print(vln_plot)
dev.off()

# 3. Filter cells
# nFeature_RNA > 200 (remove empty droplets)
# nFeature_RNA < 2500 (remove doublets)
# percent.mt < 5 (remove dying cells)
cat("=== Filtering cells ===\n")
cat("Before filtering:", ncol(pbmc), "cells\n")
pbmc_filtered <- subset(
  pbmc, 
  subset = nFeature_RNA > 200 & nFeature_RNA < 2500 & percent.mt < 5
)
cat("After filtering: ", ncol(pbmc_filtered), "cells\n")

# 4. Save filtered object
saveRDS(pbmc_filtered, "data/processed/pbmc_filtered.rds")
cat("\nSaved to: data/processed/pbmc_filtered.rds\n")
