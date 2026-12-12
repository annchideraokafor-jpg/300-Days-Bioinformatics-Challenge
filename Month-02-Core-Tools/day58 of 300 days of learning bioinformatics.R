### Day 58: Biological Data Structures in Bioconductor

#**Aim:** Learn how Bioconductor organizes gene expression data.

#**Key concepts:**
  #- `ExpressionSet`: Stores expression measurements alongside sample and feature metadata.
#- `SummarizedExperiment`: Stores assay data with associated row and column metadata.
#- `exprs()` and `assay()`: Extract expression or assay data.
#- `pData()`, `rowData()`, and `colData()`: Inspect metadata.

#**Application:** These data structures help researchers organize gene expression datasets for downstream bioinformatics analysis.


library(Biobase)
expression_data <- matrix(
  c(5.2, 6.1, 7.3,
    4.8, 8.2, 6.7),
  nrow = 3,
  ncol = 2
)

rownames(expression_data) <- c("GENE1", "GENE2", "GENE3")
colnames(expression_data) <- c("Sample1", "Sample2")

expression_data
expression_set <- ExpressionSet(
  assayData = expression_data
)

expression_set
exprs(expression_set)
featureNames(expression_set)
sampleNames(expression_set)
dim(expression_set)
nrow(exprs(expression_set))
ncol(exprs(expression_set))
sample_info <- data.frame(
  treatment = c("Control", "Treatment"),
  row.names = c("Sample1", "Sample2")
)

phenoData(expression_set) <- AnnotatedDataFrame(sample_info)

pData(expression_set)



#Introduction to SummarizedExperiment
BiocManager::install(
  "SummarizedExperiment",
  ask = FALSE,
  update = FALSE
)
library(SummarizedExperiment)
se <- SummarizedExperiment(
  assays = list(counts = expression_data)
)

se

assay(se)
rowData(se)
colData(se)
dim(se)



