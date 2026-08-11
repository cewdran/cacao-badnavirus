#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 4) stop("Usage: 08_differential_expression.R COUNTS METADATA COMPARISONS OUT_DIR")
suppressPackageStartupMessages({
  library(DESeq2)
  library(ggplot2)
  library(pheatmap)
})

counts_table <- read.delim(args[[1]], check.names = FALSE)
rownames(counts_table) <- counts_table[[1]]
count_matrix <- as.matrix(round(counts_table[, -1, drop = FALSE]))
metadata <- read.delim(args[[2]], row.names = 1, check.names = FALSE)
comparisons <- read.delim(args[[3]], stringsAsFactors = FALSE)
out_dir <- args[[4]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

missing <- setdiff(colnames(count_matrix), rownames(metadata))
if (length(missing)) stop("Metadata missing for: ", paste(missing, collapse = ", "))
metadata <- metadata[colnames(count_matrix), , drop = FALSE]

for (i in seq_len(nrow(comparisons))) {
  item <- comparisons[i, ]
  factor_name <- item$factor
  metadata[[factor_name]] <- factor(metadata[[factor_name]])
  dds <- DESeqDataSetFromMatrix(count_matrix, metadata, design = as.formula(paste("~", factor_name)))
  dds <- dds[rowSums(counts(dds)) >= 10, ]
  dds <- DESeq(dds)
  result <- results(dds, contrast = c(factor_name, item$numerator, item$denominator))
  result_table <- data.frame(gene_id = rownames(result), as.data.frame(result), check.names = FALSE)
  write.csv(result_table, file.path(out_dir, paste0(item$comparison_id, ".csv")), row.names = FALSE)
  vsd <- vst(dds, blind = FALSE)
  pdf(file.path(out_dir, paste0(item$comparison_id, "_pca.pdf")), 7, 6)
  print(plotPCA(vsd, intgroup = factor_name))
  dev.off()
}

