# Day 63 — Week 9 and Phase 1 Recap
#
# Aim: Bring together the Week 9 Bioconductor work in one script.
#
# Steps covered:
# - Build a gene-by-sample matrix and load it into a SummarizedExperiment
# - Attach sample (colData) and gene (rowData) information
# - Filter low-count genes
# - Log2-transform the counts
# - Compare control vs disease for each gene
# - Plot the samples and the group differences


library(SummarizedExperiment)

# 1. Build the count matrix (genes in rows, samples in columns)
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

# 2. Attach information about samples and genes
sample_info <- DataFrame(
  condition = c("control", "control", "disease", "disease"),
  row.names = colnames(counts)
)
gene_info <- DataFrame(
  chromosome = c("17", "21", "6", "19", "11"),
  row.names = rownames(counts)
)

se <- SummarizedExperiment(
  assays = list(counts = counts),
  colData = sample_info,
  rowData = gene_info
)
dim(se)   # before filtering

# 3. Filter out barely-expressed genes
se <- se[rowSums(assay(se)) >= 20, ]
dim(se)   # after filtering

# 4. Log-transform
assay(se, "log2counts") <- log2(assay(se, "counts") + 1)
log_counts <- assay(se, "log2counts")

# 5. Compare control vs disease
control_mean <- rowMeans(log_counts[, se$condition == "control"])
disease_mean <- rowMeans(log_counts[, se$condition == "disease"])

results <- data.frame(
  gene = rownames(se),
  chromosome = rowData(se)$chromosome,
  control_mean,
  disease_mean,
  log2_difference = disease_mean - control_mean
)
rownames(results) <- NULL

results$direction <- ifelse(results$log2_difference > 0.3, "higher in disease",
                            ifelse(results$log2_difference < -0.3, "lower in disease", "similar"))
results

# 6. Plot
boxplot(log_counts,
        col = ifelse(se$condition == "control", "steelblue", "tomato"),
        main = "Log2 Counts per Sample",
        xlab = "Sample",
        ylab = "log2(count + 1)")
legend("topright", legend = c("control", "disease"), fill = c("steelblue", "tomato"))

barplot(results$log2_difference,
        names.arg = results$gene,
        col = "darkgreen",
        main = "Disease vs Control (log2 difference)",
        xlab = "Gene",
        ylab = "log2 difference")