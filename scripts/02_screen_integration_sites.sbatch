#!/usr/bin/env bash
#SBATCH --job-name=cacao_integration
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/integration_samples.tsv}
source "$config"

: "${SURVIRUS_EXECUTABLE:?Set the SurVirus surveyor executable path}"
: "${SDUST_EXECUTABLE:?Set the sdust executable path}"
threads=${THREADS:-8}
out_dir="$RESULTS_DIR/integration_screen"
mkdir -p "$out_dir" logs

# SurVirus is retained because it was used in the source notebook. It is a
# legacy Python 2 workflow; install and validate it separately before use.
tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1 read2 virus_fasta; do
  [[ -n "$sample" ]] || continue
  sample_dir="$out_dir/$sample"
  refs="$sample_dir/references"
  work="$sample_dir/work"
  inputs="$sample_dir/inputs"
  mkdir -p "$refs" "$work" "$inputs" "$sample_dir/results"
  cp "$HOST_REFERENCE" "$refs/host.fa"
  cp "$virus_fasta" "$refs/virus.fa"
  cat "$refs/host.fa" "$refs/virus.fa" > "$refs/host_virus.fa"
  for fasta in "$refs/host.fa" "$refs/virus.fa" "$refs/host_virus.fa"; do
    bwa index "$fasta"
    samtools faidx "$fasta"
  done

  input1="$read1"
  input2="$read2"
  if [[ "$read1" == *.gz ]]; then
    input1="$inputs/${sample}_R1.fastq"
    gzip -cd "$read1" > "$input1"
  fi
  if [[ "$read2" == *.gz ]]; then
    input2="$inputs/${sample}_R2.fastq"
    gzip -cd "$read2" > "$input2"
  fi

  "$SURVIRUS_EXECUTABLE" "$input1,$input2" "$work" \
    "$refs/host.fa" "$refs/virus.fa" "$refs/host_virus.fa" \
    --fq --dust "$SDUST_EXECUTABLE" --threads "$threads"
  cp -a "$work/." "$sample_dir/results/"
done
