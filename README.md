# Cacao badnavirus discovery and multi-omics workflows

Sanitized, documented workflows reconstructed from the cacao badnavirus project
notebook. They cover host/virus mapping, endogenous viral element screening,
reference-guided and long-read assembly, structural comparison, small-RNA
mapping, and RNA-seq differential expression. No publication association is
claimed for this repository.

## Scripts

- `01_map_contigs_and_reads.sbatch` — map contigs or paired reads against host
  and virus references.
- `02_screen_integration_sites.sbatch` — prepare host/virus alignments for an
  integration-site workflow such as SurVirus.
- `03_reference_guided_virus_assembly.sbatch` — per-sample virus consensus.
- `04_assemble_nanopore_reads.sbatch` — Porechop/SeqKit/Flye long-read assembly.
- `05_compare_host_genomes_with_syri.sbatch` — minimap2/SyRI structural
  comparisons defined by a manifest.
- `06_map_small_rna.sbatch` and `07_plot_small_rna_strands.R` — small-RNA
  length/strand analysis.
- `08_differential_expression.R` — DESeq2 contrasts for RNA-seq counts.

Because the source notebook included many sample-specific experiments and
copied console output, the main scripts expose parameters through configuration
and manifests. The complete sanitized notes remain in `archive/` for provenance
and to retain exploratory branches.

