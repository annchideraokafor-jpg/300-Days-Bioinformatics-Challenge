### Day 59: Working with Biological Datasets

#**Aim:** Learn how to explore and summarize biological data using Bioconductor.

#**Key concepts:**
 # - Creating a gene expression matrix.
#- Exploring `SummarizedExperiment` objects.
#- Inspecting genes, samples, and dataset dimensions.
#- Calculating row and column means.
#- Identifying genes with the highest average values.

#**Application:** These skills provide a foundation for exploring transcriptomic datasets.


library(Biobase)
library(SummarizedExperiment)
expression_data <- matrix(
  c(5, 8, 6, 9,
    7, 4, 8, 5,
    3, 6, 4, 7),
  nrow = 3,
  ncol = 4
)

rownames(expression_data) <- c("MAPT", "APP", "APOE")
colnames(expression_data) <- c(
  "Sample1", "Sample2", "Sample3", "Sample4"
)

expression_data

se <- SummarizedExperiment(
  assays = list(counts = expression_data)
)

se

dim(se)
nrow(se)
ncol(se)

rownames(se)
colnames(se)

assay(se)

rowMeans(assay(se))

colMeans(assay(se))

gene_averages <- rowMeans(assay(se))

gene_averages[which.max(gene_averages)]

gene_summary <- data.frame(
  Gene = rownames(se),
  Average_Value = rowMeans(assay(se))
)

gene_summary