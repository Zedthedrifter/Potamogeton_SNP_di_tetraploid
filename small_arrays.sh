#!/bin/bash
#SBATCH --job-name="sarray" 
#SBATCH --export=ALL
#SBATCH --partition=short
#SBATCH --mem=800M
#SBATCH --array=21-126
#SBATCH --cpus-per-task=1



#===================================================================
function main {

#UNIVERSAL VARIABLES=======================================================================================================================
env_name=captus #dnadiff is in captus.bowtie2: easy353; snps: after mapping
USER=zedchen 
WORKDIR=$SCRATCH/Barcoding_km/SNP_potamogeton #
prefix=potamogeton
#SLURM_ARRAY_TASK_ID=21

####constants############
DATA=$HOME/projects/rbge/zedchen/barcoding/potamogeton_20250714/results/qc2_fastp/
CSV=$DATA/renamed.csv
#bcftools=$HOME/apps/manual/bcftools-1.22/bcftools #somehow it's broken and i had to install bcftools from source
astral=$HOME/apps/manual/ASTRAL/astral.5.7.8.jar 
REF=$WORKDIR/refs
Ptri=$REF/P_trichoides_chromosome.fasta #~50% alignment rate
Ppus=$REF/Ppusillus.chromosome.fasta #

#==========================================================================================================================================


#subdirectories
RESULT0=$WORKDIR/results/00_subsampling/
RESULT1=$WORKDIR/results/01_sorted_bam #Skip the sam stage--> pipe to bam directly
RESULT2=$WORKDIR/results/02_VCFs
RESULT3=$WORKDIR/results/03_SNP_fasta
RESULT4=$WORKDIR/results/04_IQTREE
RESULT5=$WORKDIR/results/05_ASTRAL
RESULT=$WORKDIR/results/0

#USAGES
#=============================================
function setup_dir {

mkdir $WORKDIR
mkdir $WORKDIR/results
mkdir $WORKDIR/refs
mkdir $RESULT1
mkdir $RESULT1/TRI
mkdir $RESULT1/TRI_bwa
mkdir $RESULT1/PUS
mkdir $RESULT2
mkdir $RESULT3
mkdir $RESULT4
mkdir $RESULT5
}

#read count for each sample, much faster to run in array
#zcat $DATA/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz|egrep '^\+$' -c
#zcat $DATA/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz|egrep '^\+$' -c
#zcat $RESULT0/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz|egrep '^\+$' -c
samtools view -F 4 -c $RESULT1/TRI_bwa/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam
 
}

main