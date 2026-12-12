# Day 61 — Filtering Low Counts and Log Transformation
#
# Aim: Remove barely-expressed genes, log-transform the counts, and compare
# groups on the log scale.
#
# Key concepts:
# - rowSums() with a threshold — filter out low-count genes
# - log2(counts + 1) — compress the range so large values don't dominate
# - Adding a second assay to a SummarizedExperiment (assay(se, "name") <- ...)
# - Difference of log2 means — a rough version of log2 fold change
#
# Application: Filtering and transformation come before any differential
# expression test on real RNA-seq data.


library(SummarizedExperiment)

# Counts for 5 genes across 4 samples (TREM2 and BACE1 are barely expressed)
counts <- matrix(
  c(120, 150, 135, 160,
    300, 280, 320, 310,
    5,   2,   4,   3,
    80,  95,  110, 130,
    0,   1,   0,   2),
  nrow = 5,
  ncol = 4,
  byrow = TRUE
)
rownames(counts) <- c("MAPT", "APP", "TREM2", "APOE", "BACE1")
colnames(counts) <- paste0("Sample", 1:4)

sample_info <- DataFrame(
  condition = c("control", "control", "disease", "disease"),
  row.names = colnames(counts)
)

se <- SummarizedExperiment(
  assays = list(counts = counts),
  colData = sample_info
)

# Step 1: filter out genes with very low total counts
keep <- rowSums(assay(se)) >= 20
se_filtered <- se[keep, ]

dim(se)            # before filtering
dim(se_filtered)   # after filtering
rownames(se_filtered)

# Step 2: log2 transform (the +1 avoids log of zero)
assay(se_filtered, "log2counts") <- log2(assay(se_filtered, "counts") + 1)
assayNames(se_filtered)

# Step 3: compare groups on the log scale
control_mean <- rowMeans(assay(se_filtered, "log2counts")[, se_filtered$condition == "control"])
disease_mean <- rowMeans(assay(se_filtered, "log2counts")[, se_filtered$condition == "disease"])

comparison <- data.frame(
  control_mean,
  disease_mean,
  log2_difference = disease_mean - control_mean
)
comparison