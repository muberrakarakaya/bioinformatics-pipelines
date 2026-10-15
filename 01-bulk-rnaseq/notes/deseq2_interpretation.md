# DESeq2 - Day 6

## Design

Formula: ~ cell_line + condition

- cell_line: N61311, N052611 (covariate)
- condition: control, treated (main effect)
- Contrast: condition_treated_vs_control

## Pre-filter

rowSums(counts >= 10) >= 2

- Genes before: 62,700
- Genes after:  17,348

## DE genes (padj < 0.05, |LFC| > 1)

- Up:   328
- Down: 244
- Total: 572

(Without LFC filter, DESeq2 reports 902 up + 643 down at padj < 0.1)

## Top 10 DE genes (by padj)

| Rank | Symbol  | log2FC | padj     | Function |
|-----:|---------|-------:|---------:|----------|
|    1 | GPX3    |  4.02  | 2.6e-144 | Antioxidant |
|    2 | FKBP5   |  4.22  | 2.6e-144 | GR canonical target |
|    3 | SAMHD1  |  3.82  | 4.3e-135 | Immune modulation |
|    4 | ZBTB16  |  7.02  | 6.4e-121 | PLZF, GR target |
|    5 | GLUL    |  3.04  | 8.1e-119 | Glutamine synthetase |
|    6 | TSC22D3 |  3.55  | 2.4e-96  | GILZ, anti-inflammatory |
|    7 | MAOA    |  3.25  | 1.3e-86  | Monoamine oxidase |
|    8 | SPARCL1 |  4.81  | 1.5e-79  | Cell adhesion |
|    9 | DUSP1   |  2.91  | 1.2e-68  | MKP-1, MAPK inhibitor |
|   10 | CRISPLD2|  2.86  | 4.5e-67  | Asthma-related gene |

## Biological interpretation

Dexamethasone is a synthetic glucocorticoid that binds the
glucocorticoid receptor (NR3C1). Observed response matches
canonical literature:

### Canonical GR targets confirmed
- FKBP5    (GR chaperone, feedback loop)
- TSC22D3  (GILZ, anti-inflammatory)
- DUSP1    (MKP-1, MAPK suppression)
- ZBTB16   (PLZF, transcription factor)
- CRISPLD2 (main finding of Himes et al. 2014)

### Biological theme
- Up-regulation dominates (328 up vs 244 down)
- Consistent with GR as transcriptional activator
- Anti-inflammatory signature expected in full GO analysis

## PCA interpretation

- PC1: 65% variance  condition (control vs treated)
- PC2: 32% variance  cell line (N61311 vs N052611)
- Total ~97% variance in PC1+PC2
- Replicates cluster tightly within condition
- No batch effects

## Volcano interpretation

- Asymmetric: more UP than DOWN
- 2-3 genes with padj < 10^-130 (extremely significant)
- |LFC| ranges up to +7.0 (ZBTB16)
- Expected GR-responsive signature

## MA plot interpretation

- apeglm shrinkage applied
- Low-count genes have wide LFC spread
- High-count genes cluster around LFC = 0
- Symmetric distribution

## Heatmap interpretation

- 2 major blocks:
  - ~40 genes UP in treated (blue  red)
  - ~10 genes DOWN in treated (red  blue)
- Control samples cluster together
- Treated samples cluster together
- Cell line effect secondary

## Pipeline validation

- End-to-end pipeline worked
- Top DE genes match published literature exactly
- CRISPLD2 (paper's main finding) is #10
- Ready for enrichment analysis

## Next step

- Day 7: GO/KEGG enrichment with clusterProfiler
