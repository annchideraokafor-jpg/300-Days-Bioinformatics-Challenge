# Day 64 — Flagship Project 1: Understanding the Dataset
#
# Aim: Download GSE5281 and understand it before analyzing anything.
#
# Questions answered today:
# - How many samples, and how are they split between AD and control?
# - Which brain region will the project use?
# - What do the rows represent (probes, not genes)?

library(GEOquery)
options(timeout = 1800)
dir.create("~/geo_data", showWarnings = FALSE)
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
region <- tolower(trimws(region_raw))
region[grepl("ingulate", region)] <- "posterior cingulate"
pd$region <- region

table(pd$region, pd$disease)