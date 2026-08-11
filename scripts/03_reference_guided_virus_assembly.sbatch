#!/usr/bin/env bash
#SBATCH --job-name=cacao_virus_consensus
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/paired_samples.tsv}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/virus_consensus"
mkdir -p "$out_dir" logs
bowtie2-build -f "$VIRUS_REFERENCE" "$out_dir/virus.index"
samtools faidx "$VIRUS_REFERENCE"

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1 read2; do
  [[ -n "$sample" ]] || continue
  prefix="$out_dir/$sample"
  bowtie2 -p "$threads" --very-sensitive-local -x "$out_dir/virus.index" \
    -1 "$read1" -2 "$read2" \
  | samtools view -@ "$threads" -h -b \
  | samtools sort -@ "$threads" -o "$prefix.sorted.bam"
  samtools index "$prefix.sorted.bam"
  samtools view -@ "$threads" -b -F 4 "$prefix.sorted.bam" -o "$prefix.mapped.bam"
  bcftools mpileup -f "$VIRUS_REFERENCE" "$prefix.mapped.bam" \
  | bcftools call --threads "$threads" -m -Oz -o "$prefix.vcf.gz"
  bcftools index "$prefix.vcf.gz"
  bcftools consensus -a N -H A -f "$VIRUS_REFERENCE" "$prefix.vcf.gz" \
    -o "$prefix.consensus.fasta"
done

