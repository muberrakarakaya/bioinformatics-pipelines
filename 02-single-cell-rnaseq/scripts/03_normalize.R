# 03_normalize.R - Normalization and Variable Feature Selection

suppressPackageStartupMessages({
  library(Seurat)
  library(ggplot2)
})

cat("=== Loading filtered object ===\n")
pbmc <- readRDS("data/processed/pbmc_filtered.rds")

# 1. Normalization (LogNormalize)
cat("=== Running Normalization ===\n")
pbmc <- NormalizeData(
  pbmc, 
  normalization.method = "LogNormalize", 
  scale.factor = 10000
)

# 2. Find Highly Variable Features (Top 2000)
cat("=== Finding Variable Features ===\n")
pbmc <- FindVariableFeatures(
  pbmc, 
  selection.method = "vst", 
  nfeatures = 2000
)

# Identify the 10 most highly variable genes
top10 <- head(VariableFeatures(pbmc), 10)
cat("Top 10 variable genes:\n")
print(top10)

# 3. Plot Variable Features
cat("=== Generating Variable Feature Plot ===\n")
plot1 <- VariableFeaturePlot(pbmc)
plot2 <- LabelPoints(plot = plot1, points = top10, repel = TRUE, xn = 0, yn = 0)

png("results/figures/qc_variable_features.png", width = 800, height = 600)
print(plot2)
dev.off()

# 4. Scale Data (Prepare for PCA)
cat("=== Scaling Data ===\n")
pbmc <- ScaleData(pbmc, features = rownames(pbmc))

# 5. Save
saveRDS(pbmc, "data/processed/pbmc_normalized.rds")
cat("\nSaved to: data/processed/pbmc_normalized.rds\n")
