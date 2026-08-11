#!/usr/bin/env bash
#SBATCH --job-name=cacao_syri
#SBATCH --cpus-per-task=16
#SBATCH --mem=120G
#SBATCH --time=3-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/genome_pairs.tsv}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/structural_comparisons"
mkdir -p "$out_dir" logs

tail -n +2 "$manifest" | while IFS=$'\t' read -r comparison reference query; do
  [[ -n "$comparison" ]] || continue
  prefix="$out_dir/$comparison"
  minimap2 -ax asm5 -t "$threads" --eqx "$reference" "$query" \
  | samtools sort -@ "$threads" -O BAM -o "$prefix.bam"
  samtools index "$prefix.bam"
  syri -c "$prefix.bam" -r "$reference" -q "$query" \
    -F B --prefix "$prefix."
done

