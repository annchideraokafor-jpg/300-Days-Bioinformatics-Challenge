# Day 69 — Flagship Project 1: Plotting the probe results
#
# Aim: Show how the 24 probes behave, instead of one number per gene.
#
# Plots:
# - Bar chart of the AD-minus-control difference for every probe, coloured by
#   gene, with stars for adjusted p < 0.05
# - Boxplots (with every sample as a dot) for four key probes: APP, BACE1 and
#   two MAPT probes that move in opposite directions














# Day 69 — Flagship Project 1: Plotting the probe results

library(GEOquery)
library(Biobase)

# --- Load and clean (same as Days 65-68) ---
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

# --- Per-probe comparison (Day 68) ---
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
probe_results <- probe_results[order(probe_results$gene), ]

# --- Plot 1: difference for every probe, coloured by gene ---
gene_cols <- c(APOE = "orange", APP = "tomato", BACE1 = "darkgreen",
               MAPT = "steelblue", PSEN1 = "purple", TREM2 = "gray40")
sig <- probe_results$adj_p < 0.05     # probes with adjusted p below 0.05

plot_probe_diffs <- function() {
  par(mar = c(9, 4, 3, 1))
  d <- probe_results$log2_diff
  bp <- barplot(d,
                names.arg = rownames(probe_results),
                col = gene_cols[probe_results$gene],
                las = 2, cex.names = 0.7,
                ylim = c(-1.6, 2.2),
                main = "AD vs control: difference for each probe",
                ylab = "log2 difference (AD minus control)")
  abline(h = 0)
  text(bp[sig], d[sig] + ifelse(d[sig] > 0, 0.1, -0.1), "*", cex = 1.5)
  legend("topright", legend = names(gene_cols), fill = gene_cols,
         cex = 0.8, ncol = 3)
}

# --- Plot 2: raw values for four key probes ---
key_probes <- c("200602_at"   = "APP (200602_at)",
                "217904_s_at" = "BACE1 (217904_s_at)",
                "203928_x_at" = "MAPT (203928_x_at)",
                "225379_at"   = "MAPT (225379_at)")

plot_key_probes <- function() {
  par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))
  for (p in names(key_probes)) {
    boxplot(expr_region[p, ] ~ group,
            col = c("tomato", "steelblue"),      # AD, then control
            main = key_probes[p], xlab = "", ylab = "log2 expression")
    stripchart(expr_region[p, ] ~ group, vertical = TRUE,
               method = "jitter", pch = 19, col = "gray20", add = TRUE)
  }
  par(mfrow = c(1, 1))
}

# Draw them on screen (use the arrows in the Plots tab to flip between them)
plot_probe_diffs()
plot_key_probes()

# --- Save both as images for the README (run these after you've checked the plots) ---
png("Month-03-Project-1/day69_probe_differences.png", width = 1400, height = 700, res = 120)
plot_probe_diffs()
dev.off()

png("Month-03-Project-1/day69_key_probes.png", width = 1000, height = 900, res = 120)
plot_key_probes()
dev.off()