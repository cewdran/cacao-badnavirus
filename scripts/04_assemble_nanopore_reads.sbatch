#!/usr/bin/env bash
#SBATCH --job-name=cacao_nanopore
#SBATCH --cpus-per-task=16
#SBATCH --mem=120G
#SBATCH --time=3-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/long_read_samples.tsv}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/nanopore"
mkdir -p "$out_dir" logs

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample reads; do
  [[ -n "$sample" ]] || continue
  sample_dir="$out_dir/$sample"
  mkdir -p "$sample_dir"
  porechop -i "$reads" -o "$sample_dir/trimmed.fastq.gz" --threads "$threads"
  seqkit seq -m 1000 "$sample_dir/trimmed.fastq.gz" -o "$sample_dir/trimmed.min1kb.fastq.gz"
  flye --nano-hq "$sample_dir/trimmed.min1kb.fastq.gz" \
    --genome-size "${FLYE_GENOME_SIZE:-350m}" \
    --threads "$threads" --out-dir "$sample_dir/flye"
  minimap2 -ax "${MINIMAP_PRESET:-map-ont}" -t "$threads" \
    "$VIRUS_REFERENCE" "$sample_dir/trimmed.min1kb.fastq.gz" \
  | samtools sort -@ "$threads" -o "$sample_dir/virus_reads.sorted.bam"
  samtools index "$sample_dir/virus_reads.sorted.bam"
done
