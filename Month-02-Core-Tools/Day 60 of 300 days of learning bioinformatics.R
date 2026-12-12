# Day 60 — Sample and Gene Metadata in SummarizedExperiment
#
# Aim: Attach sample information (colData) and gene information (rowData)
# to an expression matrix, then use them to subset and compare groups.
#
# Key concepts:
# - colData() — information about samples (e.g., control vs disease)
# - rowData() — information about genes (e.g., chromosome)
# - Subsetting an object by sample group: se[, se$condition == "disease"]
# - Comparing group means per gene
#
# Application: This is the setup for differential expression. The matrix
# holds the numbers, and the metadata says which samples belong to which group.


library(SummarizedExperiment)

expression_data <- matrix(
  c(5, 8, 6, 9,
    7, 4, 8, 5,
    3, 6, 4, 7),
  nrow = 3,
  ncol = 4,
  byrow = TRUE
)
rownames(expression_data) <- c("MAPT", "APP", "APOE")
colnames(expression_data) <- c("Sample1", "Sample2", "Sample3", "Sample4")

# Information about the samples (columns)
sample_info <- DataFrame(
  condition = c("control", "control", "disease", "disease"),
  row.names = colnames(expression_data)
)

# Information about the genes (rows)
gene_info <- DataFrame(
  chromosome = c("17", "21", "19"),
  row.names = rownames(expression_data)
)

se <- SummarizedExperiment(
  assays = list(counts = expression_data),
  colData = sample_info,
  rowData = gene_info
)

se
colData(se)
rowData(se)

# Subset: disease samples only
disease_se <- se[, se$condition == "disease"]
assay(disease_se)

# Compare group means for each gene
control_mean <- rowMeans(assay(se)[, se$condition == "control"])
disease_mean <- rowMeans(assay(se)[, se$condition == "disease"])

comparison <- data.frame(
  control_mean,
  disease_mean,
  difference = disease_mean - control_mean
)
comparison