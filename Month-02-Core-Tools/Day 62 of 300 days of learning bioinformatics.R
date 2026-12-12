# Day 62 — Plotting the Data
#
# Aim: Visualize the filtered, log-transformed data from Day 61.
#
# Key concepts:
# - boxplot() — shows the middle value and spread of each sample
# - Colouring by group with ifelse() on the sample metadata
# - rbind() + barplot(beside = TRUE) — grouped bars for control vs disease
#
# Application: A boxplot per sample is a standard quality check. If one sample
# looks very different from the rest, it needs a closer look before any
# comparison between groups.



library(SummarizedExperiment)

# Same data as Day 61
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

# Filter and log-transform (Day 61)
se <- se[rowSums(assay(se)) >= 20, ]
assay(se, "log2counts") <- log2(assay(se, "counts") + 1)

log_counts <- assay(se, "log2counts")

# Plot 1: boxplot of each sample, coloured by group
group_colors <- ifelse(se$condition == "control", "steelblue", "tomato")

boxplot(log_counts,
        col = group_colors,
        main = "Log2 Counts per Sample",
        xlab = "Sample",
        ylab = "log2(count + 1)")
legend("topright",
       legend = c("control", "disease"),
       fill = c("steelblue", "tomato"))

# Plot 2: mean expression per gene, control vs disease
control_mean <- rowMeans(log_counts[, se$condition == "control"])
disease_mean <- rowMeans(log_counts[, se$condition == "disease"])
mean_matrix <- rbind(control = control_mean, disease = disease_mean)

barplot(mean_matrix,
        beside = TRUE,
        col = c("steelblue", "tomato"),
        main = "Mean log2 Expression by Group",
        xlab = "Gene",
        ylab = "Mean log2(count + 1)",
        legend.text = rownames(mean_matrix),
        args.legend = list(x = "topright"))