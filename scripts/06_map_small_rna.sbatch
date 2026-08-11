#!/usr/bin/env bash
#SBATCH --job-name=cacao_small_rna
#SBATCH --cpus-per-task=16
#SBATCH --mem=48G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/small_rna_samples.tsv}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/small_rna"
mkdir -p "$out_dir" logs
bowtie-build -f "$VIRUS_REFERENCE" "$out_dir/virus.index"
printf 'sample_id\treference\tposition\tstrand\tread_length\tcount\n' \
  > "$out_dir/read_profiles.tsv"

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1; do
  [[ -n "$sample" ]] || continue
  trimmed="$out_dir/${sample}.15-32nt.fastq.gz"
  cutadapt -a "$SMALL_RNA_ADAPTER" -m 15 -M 32 -o "$trimmed" "$read1" \
    > "$out_dir/${sample}.cutadapt.log"
  bowtie -x "$out_dir/virus.index" -n 1 --threads "$threads" -q "$trimmed" \
    -S "$out_dir/${sample}.sam"
  samtools view -bS "$out_dir/${sample}.sam" \
  | samtools sort -o "$out_dir/${sample}.sorted.bam"
  samtools index "$out_dir/${sample}.sorted.bam"

  samtools view -F 20 "$out_dir/${sample}.sorted.bam" \
  | awk -v sample="$sample" 'BEGIN{OFS="\t"} {key=$3 OFS $4 OFS length($10); n[key]++}
      END{for(key in n) print sample,key,"+",n[key]}' \
  | awk 'BEGIN{OFS="\t"} {print $1,$2,$3,$5,$4,$6}' >> "$out_dir/read_profiles.tsv"
  samtools view -f 16 -F 4 "$out_dir/${sample}.sorted.bam" \
  | awk -v sample="$sample" 'BEGIN{OFS="\t"} {key=$3 OFS $4 OFS length($10); n[key]++}
      END{for(key in n) print sample,key,"-",n[key]}' \
  | awk 'BEGIN{OFS="\t"} {print $1,$2,$3,$5,$4,$6}' >> "$out_dir/read_profiles.tsv"
done

