# 01_load_data.R - Load PBMC 3k data and create Seurat object

suppressPackageStartupMessages({
  library(Seurat)
})

cat("=== Loading 10x data ===\n")
# Read the 10x data (sparse matrix)
counts <- Read10X(data.dir = "data/raw/filtered_gene_bc_matrices/hg19/")
cat("Dimensions (genes x cells):", paste(dim(counts), collapse = " x "), "\n")

cat("\n=== Creating Seurat object ===\n")
# Create Seurat object with minimal filtering
# min.cells: Keep genes expressed in at least 3 cells
# min.features: Keep cells with at least 200 genes
pbmc <- CreateSeuratObject(
  counts      = counts,
  project     = "pbmc3k",
  min.cells   = 3,
  min.features = 200
)

cat("\n=== After filtering ===\n")
print(pbmc)

# Save the object for the next steps (QC)
saveRDS(pbmc, "data/processed/pbmc_raw.rds")
cat("\nSaved to: data/processed/pbmc_raw.rds\n")
