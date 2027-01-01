
# Day 68 — Flagship Project 1: Checking probes one by one
#
# Aim: Find out why averaging probes and picking the best probe gave different
# answers for BACE1, by comparing AD and control for every probe separately.
#
# Key checks:
# - Per-probe group differences and p-values
# - Overall expression level of each probe (low = closer to background)
# - Whether a gene's probes move together across samples
# - What each probe is designed to measure
#
# Takeaway: A gene-level result is only as good as the probes behind it.















# Day 68 — Flagship Project 1: Checking probes one by one

library(GEOquery)
library(Biobase)

# --- Load and clean (same as Days 65-67) ---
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

keep_samples <- pd$region == "hippocampus"
expr_region <- log2(exprs(gse)[, keep_samples] + 1)
meta_region <- pd[keep_samples, ]
group <- meta_region$disease

genes_of_interest <- c("MAPT", "APP", "PSEN1", "APOE", "BACE1", "TREM2")
probe_info <- fData(gse)
probe_hits <- probe_info[probe_info$`Gene Symbol` %in% genes_of_interest,
                         c("ID", "Gene Symbol")]

# --- Compare AD vs control for every probe separately ---
probe_results <- t(sapply(probe_hits$ID, function(p) {
  ad  <- expr_region[p, group == "AD"]
  ctl <- expr_region[p, group == "control"]
  c(mean_all = mean(expr_region[p, ]),
    mean_control = mean(ctl),
    mean_AD = mean(ad),
    log2_diff = mean(ad) - mean(ctl),
    p_value = t.test(ad, ctl)$p.value)
}))
probe_results <- as.data.frame(probe_results)
probe_results$gene <- probe_hits$`Gene Symbol`
probe_results$adj_p <- p.adjust(probe_results$p_value, method = "BH")
probe_results[, 1:5] <- round(probe_results[, 1:5], 4)
probe_results$adj_p <- round(probe_results$adj_p, 4)
probe_results <- probe_results[order(probe_results$gene), ]

probe_results

# --- Zoom in on BACE1 ---
bace_probes <- probe_hits$ID[probe_hits$`Gene Symbol` == "BACE1"]

probe_results[bace_probes, ]

# Do BACE1's probes move together across the samples?
round(cor(t(expr_region[bace_probes, ])), 2)

# What does each BACE1 probe measure?
probe_info[bace_probes, c("Gene Title", "Representative Public ID", "Sequence Type")]