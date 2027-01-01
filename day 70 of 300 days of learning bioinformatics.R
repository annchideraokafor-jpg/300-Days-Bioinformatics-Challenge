# Project 1: Do AD-related genes differ between Alzheimer's and control brains? (GSE5281, hippocampus)

### A first project on real data, done at the end of Phase 1 of my 300-day bioinformatics challenge.
### It uses a public Alzheimer's brain expression dataset from GEO and asks one question.

## Question

### In the hippocampus, are MAPT, APP, PSEN1, APOE, BACE1 and TREM2 expressed differently between Alzheimer's disease (AD) and control samples?

## Data

#- Dataset: GSE5281 from the Gene Expression Omnibus (GEO)
#- Platform: Affymetrix HG-U133 Plus 2.0 microarray (GPL570), so this is **microarray data, not RNA-seq**
#  - Size: 161 samples (87 AD, 74 control) from six brain regions, with 54,675 probes
#- Subset used: hippocampus only, **23 samples (10 AD, 13 control)**
  
  ## Methods
  
  ### 1. Load and clean the sample labels.
  ### Disease status and brain region were split across two columns with different capitalisation, and the same region was spelled several ways, one with a hidden trailing space.
  ### I merged and standardised them (`day64`, `day65`).
  
  ### 2. Log-transform.
  ### The values ranged from about 0.1 to 144,000, so they were not on a log scale.
  ### I used `log2(value + 1)`.
  
  ### 3. Find the probes.
  ### The six genes match 24 probes (PSEN1 7, MAPT 6, BACE1 4, APOE 3, APP 3, TREM2 1).
  ### A microarray measures probes, not genes, so one gene can have several rows.
  
  ### 4. Collapse probes to genes in two ways (`day66`):
  #- Method A: average all of a gene's probes
#- Method B: keep the single probe with the highest average expression

### 5. Compare AD with control (`day67`).
### Difference in group means on the log2 scale, Welch t-test, and Benjamini-Hochberg adjustment across the six genes.

### 6. Check every probe separately (`day68`), with Benjamini-Hochberg adjustment across all 24 probes.

### 7. Plot the results (`day69`).

## Results

### Gene level, by method (adjusted p across six genes)

| Gene | Method A: difference (adj p) | Method B: difference (adj p) |
|---|---|---|
| APP | +0.38 (0.040) | +1.00 (0.002) |
| MAPT | +0.37 (0.047) | +0.26 (0.154) |
| PSEN1 | +0.07 (0.894) | -0.76 (0.052) |
| APOE | -0.33 (0.455) | +0.22 (0.332) |
| BACE1 | +0.003 (0.984) | -0.94 (0.001) |
| TREM2 | +0.95 (0.119) | +0.95 (0.089) |

### A positive difference means higher in AD.
### TREM2 has one probe, so both methods give the same difference.

### Probe level

### Five of the 24 probes have an adjusted p-value below 0.05:

| Probe | Gene | Difference (AD minus control) | Adjusted p |
|---|---|---|---|
| 200602_at | APP | +0.99 | 0.0037 |
| 217904_s_at | BACE1 | -0.94 | 0.0014 |
| 203928_x_at | MAPT | +1.13 | 0.0003 |
| 206401_s_at | MAPT | +0.82 | 0.0342 |
| 225379_at | MAPT | -1.09 | 0.0003 |

### Difference for every probe

### Key probes

## What the results show

- APP is the most consistent result. It is higher in AD with both methods.
### At probe level, however, this rests on one probe: its other two probes are not significant and one points the other way.
- Probes for the same gene often disagree.
### Every gene with more than one probe has probes pointing in both directions.

- BACE1: one probe shows a clear drop in AD, while the other three are not significant and two lean upward.
### Averaging cancels the drop, which is why Method A shows no difference.
### The four probes are not strongly correlated across samples.

- MAPT: three probes are significant, two higher in AD and one lower.
### I do not read this as MAPT being higher in AD.
### The probes may be measuring different transcripts of the gene, but I did not test that.

- PSEN1, APOE and TREM2: no result I would report.
### TREM2 shows a trend (adjusted p about 0.09 to 0.12) from a single probe.

## Limitations

- Small sample: 23 samples (10 AD, 13 control) from one region.
### Results are a first look, not conclusions.
- Probes are not genes.
### The two collapsing methods give different answers for several genes, so the gene-level result depends on a choice I could not settle with this data.
##- No adjustment for age or sex,** which are recorded in the dataset sample information.
#- Microarray, not RNA-seq,** so the values are probe intensities, not read counts.
#- I used the expression values as deposited on GEO and did not re-normalise them.
#- Six genes chosen in advance; I did not look at the rest of the genome.

## What I would do next

#- Check whether the disagreeing probes target different transcripts (for MAPT and BACE1).
#- Repeat the analysis in another brain region from the same dataset, to see whether APP still holds.
#- Include age and sex in the model.
#- Repeat the comparison on an RNA-seq dataset, which is the focus of the capstone project later in the challenge.

## Files

#| File | What it does |
#  |---|---|
#  | `project1_analysis.R` | The whole analysis, top to bottom: download, clean, subset, collapse probes, compare, plot |
 # | `day69_probe_differences.png`, `day69_key_probes.png` | The plots shown above |
  
  ### The analysis was built over Days 64-69 of the challenge and condensed into this one script.
  ### Run it from the repo root.
  ### The first run downloads the dataset (a few minutes), and later runs use the saved copy.
  
  ## Tools
  
  ### R, Bioconductor (GEOquery, Biobase)
  
  ### Part of my 300-day bioinformatics challenge.
  
  
  
 


# 1. LOAD PACKAGES --------------------------------------------

library(GEOquery)
library(Biobase)

options(timeout = 1800)

geo_dir <- path.expand("~/geo_data")
dir.create(geo_dir, showWarnings = FALSE, recursive = TRUE)


# 2. DOWNLOAD AND LOAD DATASET --------------------------------

gse <- getGEO(
  "GSE5281",
  GSEMatrix = TRUE,
  destdir = geo_dir
)

gse <- gse[[1]]

pd <- pData(gse)

# Check dataset dimensions
dim(exprs(gse))


# 3. CLEAN SAMPLE METADATA ------------------------------------

# Clean disease status

disease_raw <- ifelse(
  is.na(pd[["disease state:ch1"]]),
  pd[["Disease State:ch1"]],
  pd[["disease state:ch1"]]
)

pd$disease <- ifelse(
  grepl("Alzheimer", disease_raw),
  "AD",
  "control"
)


# Clean brain region labels

region_raw <- ifelse(
  is.na(pd[["organ region:ch1"]]),
  pd[["Organ Region:ch1"]],
  pd[["organ region:ch1"]]
)

region <- tolower(region_raw)

region <- gsub(
  "[[:space:]\u00a0]+",
  " ",
  region
)

region <- trimws(region)

region[grepl("ingulate", region)] <- "posterior cingulate"

pd$region <- region

# Check sample distribution
table(pd$region, pd$disease)


# 4. SELECT HIPPOCAMPUS SAMPLES -------------------------------

region_choice <- "hippocampus"

keep_samples <- pd$region == region_choice

sum(keep_samples)

expr_region <- log2(
  exprs(gse)[, keep_samples] + 1
)

meta_region <- pd[keep_samples, ]

group <- meta_region$disease

# Check dimensions and group sizes
dim(expr_region)

table(group)

range(expr_region)


# 5. IDENTIFY PROBES FOR GENES OF INTEREST --------------------

genes_of_interest <- c(
  "MAPT", "APP", "PSEN1",
  "APOE", "BACE1", "TREM2"
)

probe_info <- fData(gse)

probe_hits <- probe_info[
  probe_info$`Gene Symbol` %in% genes_of_interest,
  c("ID", "Gene Symbol")
]

probe_hits

table(probe_hits$`Gene Symbol`)

probe_ids <- probe_hits$ID

gene_symbols <- probe_hits$`Gene Symbol`

expr_genes <- expr_region[probe_ids, ]

dim(expr_genes)


# 6. COLLAPSE PROBES TO GENES (DAY 66) ------------------------

genes <- unique(gene_symbols)


# Method A: Average all probes belonging to each gene

avg_matrix <- t(
  sapply(genes, function(g) {
    colMeans(
      expr_genes[gene_symbols == g, , drop = FALSE]
    )
  })
)


# Method B: Select the probe with the highest average expression

best_probe <- sapply(genes, function(g) {
  
  rows <- which(gene_symbols == g)
  
  rownames(expr_genes)[
    rows[
      which.max(
        rowMeans(expr_genes[rows, , drop = FALSE])
      )
    ]
  ]
})

best_matrix <- expr_genes[best_probe, ]

rownames(best_matrix) <- genes

# Inspect selected probes
best_probe

# Check dimensions
dim(avg_matrix)
dim(best_matrix)


# Compare the two methods using correlation

probe_method_correlation <- sapply(
  genes,
  function(g) {
    cor(avg_matrix[g, ], best_matrix[g, ])
  }
)

probe_method_correlation


# 7. GENE-LEVEL DIFFERENTIAL EXPRESSION (DAY 67) ---------------

compare_groups <- function(mat) {
  
  res <- t(
    sapply(rownames(mat), function(g) {
      
      ad <- mat[g, group == "AD"]
      
      ctl <- mat[g, group == "control"]
      
      c(
        mean_control = mean(ctl),
        mean_AD = mean(ad),
        log2_diff = mean(ad) - mean(ctl),
        p_value = t.test(ad, ctl)$p.value
      )
    })
  )
  
  res <- as.data.frame(res)
  
  res$adj_p <- p.adjust(
    res$p_value,
    method = "BH"
  )
  
  res[] <- lapply(res, round, 4)
  
  res$direction <- ifelse(
    res$log2_diff > 0,
    "higher in AD",
    "lower in AD"
  )
  
  res
}


# Run both methods

results_A <- compare_groups(avg_matrix)

results_B <- compare_groups(best_matrix)

results_A

results_B


# 8. PROBE-LEVEL DIFFERENTIAL EXPRESSION (DAY 68) --------------

probe_results <- t(
  sapply(probe_hits$ID, function(p) {
    
    ad <- expr_region[p, group == "AD"]
    
    ctl <- expr_region[p, group == "control"]
    
    c(
      mean_all = mean(expr_region[p, ]),
      mean_control = mean(ctl),
      mean_AD = mean(ad),
      log2_diff = mean(ad) - mean(ctl),
      p_value = t.test(ad, ctl)$p.value
    )
  })
)

probe_results <- as.data.frame(probe_results)

probe_results$gene <- probe_hits$`Gene Symbol`

probe_results$adj_p <- p.adjust(
  probe_results$p_value,
  method = "BH"
)

probe_results[, 1:5] <- round(
  probe_results[, 1:5],
  4
)

probe_results$adj_p <- round(
  probe_results$adj_p,
  4
)

probe_results <- probe_results[
  order(probe_results$gene),
]

probe_results


# 9. INVESTIGATE BACE1 PROBES ---------------------------------

bace_probes <- probe_hits$ID[
  probe_hits$`Gene Symbol` == "BACE1"
]

# BACE1 probe-level results
probe_results[bace_probes, ]

# Correlation between BACE1 probes
round(
  cor(t(expr_region[bace_probes, ])),
  2
)

# Probe annotation information
probe_info[
  bace_probes,
  c(
    "Gene Title",
    "Representative Public ID",
    "Sequence Type"
  )
]


# 10. SAVE RESULTS --------------------------------------------

write.csv(
  results_A,
  "results_gene_average.csv"
)

write.csv(
  results_B,
  "results_gene_best_probe.csv"
)

write.csv(
  probe_results,
  "results_probe_level.csv"
)

write.csv(
  probe_method_correlation,
  "probe_method_correlation.csv"
)


