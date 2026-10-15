# 07b_summary.R - Enrichment summary from saved CSVs
suppressPackageStartupMessages({
  library(clusterProfiler)
  library(org.Hs.eg.db)
})

tables_dir <- "results/tables"

go_bp <- read.csv(file.path(tables_dir, "go_bp.csv"))
go_mf <- read.csv(file.path(tables_dir, "go_mf.csv"))
go_cc <- read.csv(file.path(tables_dir, "go_cc.csv"))
kegg  <- read.csv(file.path(tables_dir, "kegg.csv"))

lines <- c(
  "Enrichment Summary - Day 7",
  "===========================",
  "",
  "Input:",
  "  Total genes in DE result: 17,348",
  "  Significant (padj<0.05, |LFC|>1): 572",
  "  Up: 328",
  "  Down: 244",
  "  Entrez sig: 551",
  "  Entrez universe: 15,002",
  "",
  "Enrichment counts:",
  paste0("  GO BP terms: ", nrow(go_bp)),
  paste0("  GO MF terms: ", nrow(go_mf)),
  paste0("  GO CC terms: ", nrow(go_cc)),
  paste0("  KEGG pathways: ", nrow(kegg)),
  "",
  "Top 10 GO Biological Process:",
  paste0("  ", go_bp$ID[1:10], " | ", go_bp$Description[1:10],
         " | padj=", signif(go_bp$p.adjust[1:10], 3)),
  "",
  "Top 10 KEGG Pathways:",
  paste0("  ", kegg$ID[1:10], " | ", kegg$Description[1:10],
         " | padj=", signif(kegg$p.adjust[1:10], 3)),
  "",
  "Session info:",
  capture.output(sessionInfo())
)

writeLines(lines, file.path(tables_dir, "enrichment_summary.txt"))
cat("Saved:", file.path(tables_dir, "enrichment_summary.txt"), "\n")
