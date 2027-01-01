# Day 65 — Flagship Project 1: Choosing a Region and Finding the Genes

# Aim: Narrow the dataset to one brain region, then find the probes that
# measure the genes of interest.
#
# Key steps:
# - Reload the saved dataset and clean the disease and region labels
# - Keep only the hippocampus samples (23 of 161)
# - Check the AD vs control split in that region
# - Look up the probes for MAPT, APP, PSEN1, APOE, BACE1 and TREM2
#
# Takeaway: Labels that look identical can hide stray characters, and a
# microarray measures probes, not genes, so one gene can have several rows.





library(GEOquery)
library(Biobase)

# Load the dataset 
options(timeout = 1800)
gse <- getGEO("GSE5281", GSEMatrix = TRUE, destdir = path.expand("~/geo_data"))
gse <- gse[[1]]
pd <- pData(gse)

# Clean the disease and region columns 
disease_raw <- ifelse(is.na(pd[["disease state:ch1"]]),
                      pd[["Disease State:ch1"]],
                      pd[["disease state:ch1"]])
pd$disease <- ifelse(grepl("Alzheimer", disease_raw), "AD", "control")

region_raw <- ifelse(is.na(pd[["organ region:ch1"]]),
                     pd[["Organ Region:ch1"]],
                     pd[["organ region:ch1"]])
region <- tolower(region_raw)
region <- gsub("[[:space:]\u00a0]+", " ", region)  # turn odd spaces into normal ones
region <- trimws(region)
region[grepl("ingulate", region)] <- "posterior cingulate"
pd$region <- region

table(pd$region, pd$disease)

# --- Choose the brain region ---
region_choice <- "hippocampus"
keep_samples <- pd$region == region_choice
sum(keep_samples)            # should be 23

expr_region <- exprs(gse)[, keep_samples]
meta_region <- pd[keep_samples, ]

dim(expr_region)             # should be 54675 x 23
table(meta_region$disease)   # should be 10 AD and 13 control

# --- Find the probes for the genes of interest ---
genes_of_interest <- c("MAPT", "APP", "PSEN1", "APOE", "BACE1", "TREM2")
probe_info <- fData(gse)

probe_hits <- probe_info[probe_info$`Gene Symbol` %in% genes_of_interest,
                         c("ID", "Gene Symbol")]
probe_hits
table(probe_hits$`Gene Symbol`)   # probes per gene