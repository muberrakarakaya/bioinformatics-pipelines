# 04_clustering.R - PCA, Clustering, and UMAP

suppressPackageStartupMessages({
  library(Seurat)
  library(patchwork)
  library(ggplot2)
})

cat("=== Loading normalized object ===\n")
pbmc <- readRDS("data/processed/pbmc_normalized.rds")

# 1. PCA (Principal Component Analysis)
cat("=== Running PCA ===\n")
pbmc <- RunPCA(pbmc, features = VariableFeatures(object = pbmc))

# Plot Elbow Plot to decide number of PCs
cat("=== Generating Elbow Plot ===\n")
png("results/figures/qc_elbow_plot.png", width = 800, height = 600)
print(ElbowPlot(pbmc, ndims = 50))
dev.off()

# 2. Clustering (Neighbors & FindClusters)
# We use 10 PCs based on typical PBMC 3k dataset analysis
cat("=== Finding Neighbors and Clusters ===\n")
pbmc <- FindNeighbors(pbmc, dims = 1:10)
pbmc <- FindClusters(pbmc, resolution = 0.5)
cat("Number of clusters found:", length(unique(pbmc$seurat_clusters)), "\n")

# 3. UMAP (Non-linear dimensionality reduction)
cat("=== Running UMAP ===\n")
pbmc <- RunUMAP(pbmc, dims = 1:10)

# 4. Visualize UMAP
cat("=== Generating UMAP Plot ===\n")
png("results/figures/umap_clusters.png", width = 800, height = 600)
print(DimPlot(pbmc, reduction = "umap", label = TRUE, repel = TRUE))
dev.off()

# 5. Save final object
saveRDS(pbmc, "data/processed/pbmc_clustered.rds")
cat("\nSaved to: data/processed/pbmc_clustered.rds\n")
