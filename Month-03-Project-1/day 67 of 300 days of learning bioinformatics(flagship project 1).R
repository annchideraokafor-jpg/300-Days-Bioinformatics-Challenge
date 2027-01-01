# Day 67 — Flagship Project 1: AD vs control comparison
#
# Aim: Test whether MAPT, APP, PSEN1, APOE, BACE1 and TREM2 differ between
# AD and control in the hippocampus, using both probe-collapsing methods.
#
# Steps:
# - Log2-transform the values (raw range was 0.1 to ~144,000)
# - Compare group means and run a t-test per gene
# - Correct the p-values for six tests (Benjamini-Hochberg)
#
# Takeaway: A result is more believable if both methods agree. With 23
# samples, treat findings as a first look, not a conclusion.















# Day 67 — Flagship Project 1: AD vs control comparison

library(GEOquery)
library(Biobase)

# --- Load and clean (same as Days 65-66) ---
options(timeout = 1800)
gse <- getGEO("GSE5281", GSEMatrix = TRUE, destdir = path.expand("~/geo_data"))
gse <- gse[[1]]
pd <- pData(gse)

disease_raw <- ifelse(is.na(pd[["disease state:ch1"]]),
                      pd[["Disease State:ch1"]],
                      pd[["disease state:ch1"]])
pd$disease <- ifelse(grepl("Alzheimer", disease_raw), "AD", "control")

region_raw <- ifelse(is.na(pd[["organ region:ch1"]]),
                     pd[["Organ Region:ch1"]],
                     pd[["organ region:ch1"]])
region <- tolower(region_raw)
region <- gsub("[[:space:]\u00a0]+", " ", region)
region <- trimws(region)
region[grepl("ingulate", region)] <- "posterior cingulate"
pd$region <- region

# --- Hippocampus samples, on a log2 scale ---
keep_samples <- pd$region == "hippocampus"
expr_region <- log2(exprs(gse)[, keep_samples] + 1)
meta_region <- pd[keep_samples, ]
range(expr_region)           # should now be roughly 0.15 to 17

# --- Probes to genes (Day 66) ---
genes_of_interest <- c("MAPT", "APP", "PSEN1", "APOE", "BACE1", "TREM2")
probe_info <- fData(gse)
probe_hits <- probe_info[probe_info$`Gene Symbol` %in% genes_of_interest,
                         c("ID", "Gene Symbol")]
gene_symbols <- probe_hits$`Gene Symbol`
expr_genes <- expr_region[probe_hits$ID, ]
genes <- unique(gene_symbols)

avg_matrix <- t(sapply(genes, function(g) {
  colMeans(expr_genes[gene_symbols == g, , drop = FALSE])
}))

best_probe <- sapply(genes, function(g) {
  rows <- which(gene_symbols == g)
  rownames(expr_genes)[rows[which.max(rowMeans(expr_genes[rows, , drop = FALSE]))]]
})
best_matrix <- expr_genes[best_probe, ]
rownames(best_matrix) <- genes

# --- Compare AD vs control for each gene ---
group <- meta_region$disease

compare_groups <- function(mat) {
  res <- t(sapply(rownames(mat), function(g) {
    ad  <- mat[g, group == "AD"]
    ctl <- mat[g, group == "control"]
    c(mean_control = mean(ctl),
      mean_AD = mean(ad),
      log2_diff = mean(ad) - mean(ctl),
      p_value = t.test(ad, ctl)$p.value)
  }))
  res <- as.data.frame(res)
  res$adj_p <- p.adjust(res$p_value, method = "BH")
  res[] <- lapply(res, round, 4)
  res$direction <- ifelse(res$log2_diff > 0, "higher in AD", "lower in AD")
  res
}

results_A <- compare_groups(avg_matrix)    # method A: averaged probes
results_B <- compare_groups(best_matrix)   # method B: best probe

results_A
results_B