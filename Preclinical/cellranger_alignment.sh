#!/bin/bash
#SBATCH --job-name=cellranger_v2
#SBATCH --output=cellranger_v2.out
#SBATCH --error=cellranger_v2.err
#SBATCH --time=12:00:00           
#SBATCH --cpus-per-task=16       

# setup
source /data/ag_reichart_lindberg/nhadizad/miniconda3/etc/profile.d/conda.sh
conda activate /data/ag_reichart_lindberg/nhadizad/env_stuff/cellranger_v1

export PATH=/data/ag_reichart_lindberg/nhadizad/cellranger-8.0.1:$PATH

#  2. Define Variable Paths
GENOME="/data/ag_reichart_lindberg/compu_lab/GENOMES/barnyard/baboon_DanDpig_transgenes_pCMVpig/Papio_anubis_and_Sus_scrofa"
FASTQ_BASE_DIR="/data/ag_reichart_lindberg/nhadizad/nastaran/projects/xeno/data/xeno_raw_data_new_samples"
OUTPUT_DIR="/data/ag_reichart_lindberg/nhadizad/nastaran/projects/xeno/data/new_xeno_data_CR_v2"

# Ensure the new target directory exists and move into it
mkdir -p $OUTPUT_DIR
cd $OUTPUT_DIR

#3. Define the samples in batches
samples=(
  "5411-2"
  "5806-2"
  "7159"
  "7518"
  "PAV_87-1"
  "PAV_88"
  "PAV_89"
  # add sample batches one by one once each batch finishes
)

# 4. Loop Through and Run Cell Ranger (Auto-pooling L001 + L002)
for S in "${samples[@]}"; do
  echo "=========================================================="
  echo "STARTING POOLED MULTI-LANE ALIGNMENT FOR SAMPLE: $S"
  echo "Timestamp: $(date)"
  echo "=========================================================="

  cellranger count \
    --id="$S" \
    --fastqs="${FASTQ_BASE_DIR}/${S}" \
    --sample="$S" \
    --transcriptome="$GENOME" \
    --localcores=64 \
    --localmem=180 \
    --include-introns=true \
    --create-bam=true

  echo "=========================================================="
  echo "FINISHED COMBINED ALIGNMENT FOR SAMPLE: $S"
  echo "Timestamp: $(date)"
  echo "=========================================================="
  echo ""
done
