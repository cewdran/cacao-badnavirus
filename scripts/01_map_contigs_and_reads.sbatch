#!/usr/bin/env bash
#SBATCH --job-name=cacao_mapping
#SBATCH --cpus-per-task=16
#SBATCH --mem=96G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/paired_samples.tsv}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/mapping"
mkdir -p "$out_dir" logs

for pair in "host:$HOST_REFERENCE" "virus:$VIRUS_REFERENCE"; do
  label=${pair%%:*}
  reference=${pair#*:}
  bowtie2-build -f "$reference" "$out_dir/$label.index"
  samtools faidx "$reference"
done

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1 read2; do
  [[ -n "$sample" ]] || continue
  for pair in "host:$HOST_REFERENCE" "virus:$VIRUS_REFERENCE"; do
    label=${pair%%:*}
    reference=${pair#*:}
    prefix="$out_dir/${sample}.${label}"
    bowtie2 -p "$threads" --very-sensitive-local -N 1 \
      -x "$out_dir/$label.index" -1 "$read1" -2 "$read2" \
    | samtools view -@ "$threads" -h -b \
    | samtools sort -@ "$threads" -o "$prefix.sorted.bam"
    samtools index "$prefix.sorted.bam"
    samtools flagstat "$prefix.sorted.bam" > "$prefix.flagstat.txt"
    bedtools genomecov -ibam "$prefix.sorted.bam" -bg > "$prefix.bedgraph"
  done
done

