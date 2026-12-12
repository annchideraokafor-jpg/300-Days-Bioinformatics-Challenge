
# Day 57: Introduction to Bioconductor in R

#**Objective:** Learn how Bioconductor supports bioinformatics analysis in R.

#Today, I explored Bioconductor, an open-source project that provides tools for analyzing biological data, including genomic and gene expression data.

### What I learned
#- How to install and load Bioconductor packages using `BiocManager`.
#- How to install and load the `Biobase` package.
#- How to create an `ExpressionSet` object using simulated gene expression data.
#- How to inspect expression values, dimensions, gene names, and sample names.
#- How to calculate the average expression value for each gene.

### Key takeaway
#Bioconductor provides specialized tools that make biological data analysis more structured and reproducible.

#**Tools:** R, BiocManager, Biobase












R.version.string

install.packages("BiocManager")

BiocManager::version()

BiocManager::install("Biobase")

library(Biobase)
packageVersion("Biobase")


library(Biobase)

expression_data <- matrix(
  c(5.2, 6.1, 7.3, 4.8, 8.2, 6.7),
  nrow = 3,
  ncol = 2
)

rownames(expression_data) <- c("GENE1", "GENE2", "GENE3")
colnames(expression_data) <- c("Sample1", "Sample2")

expression_set <- ExpressionSet(
  assayData = expression_data
)

expression_set

exprs(expression_set)
dim(expression_set)
featureNames(expression_set)
sampleNames(expression_set)

rowMeans(exprs(expression_set))