# Single Cell RNA-seq: PBMC 3k

Complete single-cell transcriptomics workflow using **Seurat v5**. This module performs quality control, clustering, and cell type annotation on 10x Genomics' PBMC 3k dataset (Peripheral Blood Mononuclear Cells).

**Status:** Complete

## Dataset

- **Source:** 10x Genomics (https://support.10xgenomics.com/single-cell-gene-expression/datasets)
- **Tissue:** Peripheral Blood Mononuclear Cells (PBMC)
- **Species:** Homo sapiens
- **Cells:** ~2,700
- **Genes:** ~13,700 (after filtering)

## Workflow & Scripts

1. **01_load_data.R**: Reads 10x sparse matrices and creates the Seurat object.
2. **02_qc.R**: Calculates mitochondrial percent (percent.mt), visualizes QC metrics (Violin plots), and filters out dead cells (mt > 5%) and doublets (features > 2500).
3. **03_normalize.R**: Log-normalizes the data and selects the top 2,000 highly variable genes (HVGs).
4. **04_clustering.R**: Runs PCA, constructs a Shared Nearest Neighbor (SNN) graph, and performs Louvain clustering. Generates UMAP.
5. **05_annotation.R**: Finds cluster marker genes and annotates them using canonical PBMC markers (e.g., CD3D, LYZ, MS4A1).
6. **06_plot_legend_umap.R**: Regenerates the final UMAP with a clean side legend.

## Results Summary

- **Total cells passing QC:** ~2,600
- **Clusters identified:** 9
- **Cell types identified:**
  - CD4+ T cells (CD3D+, IL7R+)
  - CD8+ T cells (CD8A+)
  - B cells (MS4A1+)
  - CD14+ Monocytes (CD14+, LYZ+)
  - FCGR3A+ Monocytes (FCGR3A+)
  - NK cells (GNLY+, NKG7+)
  - Dendritic cells
  - Platelets (PPBP+)

## Key Biological Findings

1. **T cells dominate the immune landscape:** As expected in whole blood, the largest clusters correspond to CD4+ and CD8+ T cells.
2. **Monocyte heterogeneity:** We clearly separated classical (CD14+) and non-classical (FCGR3A+) monocytes.
3. **Clear marker separation:** The DotPlot (dotplot_markers.png) visually confirms that canonical markers are exclusively expressed in their respective clusters (e.g., LYZ only in monocytes, MS4A1 only in B cells).

## Figures

- qc_violin_before.png : Violin plots showing QC metrics before filtering.
- qc_variable_features.png : Top 2,000 highly variable genes.
- qc_elbow_plot.png : PCA elbow plot to determine optimal dimensions.
- umap_clusters.png : Initial UMAP with numeric clusters.
- dotplot_markers.png : Dot plot showing expression of canonical marker genes across clusters.
- umap_annotated_legend.png : Final UMAP with annotated cell types and a side legend.

## Tools

- **Seurat (v5.x):** Core single-cell analysis framework.
- **dplyr / ggplot2:** Data manipulation and visualization.
- **patchwork:** Combining multiple plots.

## How to Run

Run the scripts sequentially from the module directory:

Rscript scripts/01_load_data.R
Rscript scripts/02_qc.R
Rscript scripts/03_normalize.R
Rscript scripts/04_clustering.R
Rscript scripts/05_annotation.R
Rscript scripts/06_plot_legend_umap.R

## References

- Hao Y, et al. (2021) Integrated analysis of multimodal single-cell data. Cell 184:3573-3587.
- Satija R, et al. (2015) Spatial reconstruction of single-cell gene expression data. Nature Biotechnology 33:495-502.

## License

MIT
