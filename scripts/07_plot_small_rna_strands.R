#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("Usage: 07_plot_small_rna_strands.R READ_PROFILES OUTPUT_PDF")
suppressPackageStartupMessages(library(ggplot2))

profiles <- read.delim(args[[1]], stringsAsFactors = FALSE)
profiles$signed_count <- ifelse(profiles$strand == "-", -profiles$count, profiles$count)
p <- ggplot(profiles, aes(x = position, y = signed_count, fill = factor(read_length))) +
  geom_col(width = 1) + facet_grid(sample_id ~ reference, scales = "free_x") +
  theme_bw() + labs(x = "Reference position", y = "Read count (+/- strand)",
                    fill = "Length (nt)")
ggsave(args[[2]], p, width = 14, height = max(5, 2 * length(unique(profiles$sample_id))))

