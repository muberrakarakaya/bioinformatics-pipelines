# 05_annotation.R - Cell Type Annotation using Marker Genes

suppressPackageStartupMessages({
  library(Seurat)
  library(ggplot2)
  library(dplyr)
})

cat("=== Loading clustered object ===\n")
pbmc <- readRDS("data/processed/pbmc_clustered.rds")

# 1. Find Marker Genes for all clusters
cat("=== Finding marker genes for each cluster (this may take 1-2 minutes) ===\n")
# only.pos = TRUE means we only want genes UP-regulated in a cluster
pbmc.markers <- FindAllMarkers(pbmc, only.pos = TRUE, min.pct = 0.25, logfc.threshold = 0.25)

# Save markers to CSV
write.csv(pbmc.markers, "results/tables/cluster_markers.csv", row.names = FALSE)

# Show top 3 genes for each cluster
top3 <- pbmc.markers %>% group_by(cluster) %>% top_n(n = 3, wt = avg_log2FC)
cat("\nTop 3 marker genes per cluster:\n")
print(top3[, c("cluster", "gene", "avg_log2FC")])

# 2. Visualize canonical marker genes with a DotPlot
cat("=== Generating DotPlot for canonical PBMC markers ===\n")
# These are the classic immune cell markers
canonical_markers <- c("CD3D", "IL7R",  # T cells
                       "CD8A",          # CD8 T cells
                       "MS4A1",         # B cells
                       "CD14", "LYZ",   # CD14 Monocytes
                       "FCGR3A",        # FCGR3A Monocytes
                       "GNLY", "NKG7",  # NK cells
                       "PPBP")          # Platelets

png("results/figures/dotplot_markers.png", width = 1000, height = 500)
print(DotPlot(pbmc, features = canonical_markers) + RotatedAxis())
dev.off()

# 3. Manual Annotation based on PBMC 3k standard known clusters
# We map the cluster numbers (0-8) to actual biological names based on the markers we saw.
cat("=== Assigning cell type names to clusters ===\n")
new.cluster.ids <- c(
  "0" = "CD4 T cells",
  "1" = "CD14 Monocytes",
  "2" = "B cells",
  "3" = "Platelets",
  "4" = "CD8 T cells",
  "5" = "Naive CD4 T",
  "6" = "FCGR3A Monocytes",
  "7" = "Dendritic cells",
  "8" = "Platelets"
)

# Apply new names
pbmc <- RenameIdents(pbmc, new.cluster.ids)
# Add to metadata as well
pbmc$cell_type <- Idents(pbmc)

# 4. Plot final annotated UMAP
cat("=== Generating final annotated UMAP ===\n")
png("results/figures/umap_annotated.png", width = 900, height = 600)
print(DimPlot(pbmc, reduction = "umap", label = TRUE, repel = TRUE) + NoLegend())
dev.off()

# 5. Save final object
saveRDS(pbmc, "data/processed/pbmc_annotated.rds")
cat("\nSaved to: data/processed/pbmc_annotated.rds\n")
