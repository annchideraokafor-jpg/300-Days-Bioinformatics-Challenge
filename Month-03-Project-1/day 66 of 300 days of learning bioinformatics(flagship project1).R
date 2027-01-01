# Day 66 — Flagship Project 1: From probes to genes
#
# Aim: Turn 24 probe rows into one row per gene, using two methods.
#
# Methods:
# - A: average all probes for a gene
# - B: keep the probe with the highest average expression
#
# Takeaway: There's no single correct way to collapse probes. Checking whether
# two reasonable methods agree shows how much the choice matters.



# Day 66 — Flagship Project 1: From probes to genes
# (run Day 65 first so expr_region, probe_hits and meta_region exist)

# Pull out only the rows for the genes of interest
probe_ids <- probe_hits$ID
gene_symbols <- probe_hits$`Gene Symbol`
expr_genes <- expr_region[probe_ids, ]

dim(expr_genes)        # 24 probes x 23 samples

# Check the scale of the values
range(expr_region)

genes <- unique(gene_symbols)

# Method A: average all the probes for each gene
avg_matrix <- t(sapply(genes, function(g) {
  colMeans(expr_genes[gene_symbols == g, , drop = FALSE])
}))

# Method B: keep the single probe with the highest average expression
best_probe <- sapply(genes, function(g) {
  rows <- which(gene_symbols == g)
  rownames(expr_genes)[rows[which.max(rowMeans(expr_genes[rows, , drop = FALSE]))]]
})
best_matrix <- expr_genes[best_probe, ]
rownames(best_matrix) <- genes

best_probe             # which probe was chosen for each gene
dim(avg_matrix)        # 6 genes x 23 samples
dim(best_matrix)       # 6 genes x 23 samples

# Do the two methods agree? Correlation across samples, gene by gene
sapply(genes, function(g) cor(avg_matrix[g, ], best_matrix[g, ]))