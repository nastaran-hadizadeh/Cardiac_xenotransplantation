#!/bin/sh 
#SBATCH --account=core-med1
#SBATCH --mem=86G
#SBATCH --cpus-per-task=12
#SBATCH --gres=gpu:a100:1               
#SBATCH --partition=jobs-gpu
#SBATCH --time=06:00:00                
#SBATCH --array=1-5%5    
#SBATCH -J Clin_Parallel_CB
#SBATCH -o /data2/core-med1/nhadizad/nastaran/xeno_2/data/clinical_post_CB/cb_logs/slurm_%A_%a.log
#SBATCH -e /data2/core-med1/nhadizad/nastaran/xeno_2/data/clinical_post_CB/cb_logs/slurm_%A_%a.err

# 1. setup
LIST="/data2/core-med1/nhadizad/nastaran/xeno_2/data/post_CB/cellbender_samples.txt"
MATRIX_DIR="/data2/core-med1/nhadizad/nastaran/xeno_2/data/post_CR"
OUTDIR="/data2/core-med1/nhadizad/nastaran/xeno_2/data/post_CB"

# singularity container path with the sif file with CB
CONTAINER="/data2/core-med1/nhadizad/nastaran/xeno_2/data/post_CB_v1/cellbender_V3_SIF/cellbender_030.sif"

LEARNING_R=1e-5
EPOCHS=110

# 2. Dynamic line extraction via slurm array index
line=$(awk "NR==$SLURM_ARRAY_TASK_ID" "$LIST")

OUTNAME=$(echo "$line" | awk -F'\t' '{print $1}')
INCLUDE=$(echo "$line" | awk -F'\t' '{print $3}')
EXPECTED=$(echo "$line" | awk -F'\t' '{print $4}')

# Target the clinical raw matrices directory
PATH_IN="${MATRIX_DIR}/${OUTNAME}"

echo "=========================================================="
echo "Array Task ID (Row Number): $SLURM_ARRAY_TASK_ID"
echo "LAUNCHING PARALLEL CELLBENDER RUN FOR SAMPLE: $OUTNAME"
echo "Expected Cells: $EXPECTED | Total Droplets Included: $INCLUDE"
echo "Timestamp: $(date)"
echo "=========================================================="

# 3. directory verification & final execution setup
mkdir -p "${OUTDIR}/${OUTNAME}"
# Ensure the log directory exists
mkdir -p /data2/core-med1/nhadizad/nastaran/xeno_2/data/_post_CB/cb_logs
cd "${OUTDIR}/${OUTNAME}"

# Core Execution ---
singularity exec --nv -B /data2/core-med1/ \
        --pwd "${OUTDIR}/${OUTNAME}" \
        "$CONTAINER" \
        cellbender remove-background \
                 --input "${PATH_IN}/raw_feature_bc_matrix.h5" \
                 --output "${OUTDIR}/${OUTNAME}/${OUTNAME}_cellbender.h5" \
                 --cuda \
                 --expected-cells "${EXPECTED}" \
                 --total-droplets-included "${INCLUDE}" \
                 --learning-rate "${LEARNING_R}" \
                 --epochs "${EPOCHS}"

echo "=========================================================="
echo "FINISHED PARALLEL RUN FOR SAMPLE: $OUTNAME"
echo "Timestamp: $(date)"
echo "=========================================================="
