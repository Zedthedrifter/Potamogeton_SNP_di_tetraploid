#!/bin/bash
#SBATCH --job-name="potaref"
#SBATCH --export=ALL
#SBATCH --partition=medium
#SBATCH --mem=2G 

#but a few files actually doesn't exist

function download_natans {

OUTFILE=$1

wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242052.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242053.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242054.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242055.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242056.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242057.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242058.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242059.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242060.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242061.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242062.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242063.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242064.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242065.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242066.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242067.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242068.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242069.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242070.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242071.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242072.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242073.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242074.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242075.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242076.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ242077.1 -O - >> $OUTFILE

}

function download_pusillus {

OUTFILE=$1

wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286224.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286225.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286226.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286227.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286228.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286229.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286230.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286231.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286232.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286233.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286234.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286235.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286236.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286237.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286238.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ286239.1 -O - >> $OUTFILE
}

function download_crispus {

OUTFILE=$1

wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297760.1 -O - >> $OUTFILE
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297761.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297762.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297763.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297764.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297765.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297766.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297767.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297768.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297769.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297770.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297771.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297772.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297773.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297774.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297775.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297776.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297777.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297778.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297779.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297780.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297781.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297782.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297783.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297784.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297785.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297786.1 -O - >> $OUTFILE 
wget https://www.ebi.ac.uk/ena/browser/api/fasta/OZ297787.1 -O - >> $OUTFILE 

}

function download_all_ref {

OUTDIR=$1

#download_caprea $OUTDIR/S_caprea.chromosome.fasta
download_natans $OUTDIR/Pnatans.chromosome.fasta
download_pusillus $OUTDIR/Ppusillus.chromosome.fasta
download_crispus $OUTDIR/Pcrispus.chromosome.fasta

}


function main {

#UNIVERSAL VARIABLES=======================================================================================================================
env_name=busco
USER=zedchen 
WORKDIR=$SCRATCH/Barcoding_km/SNP_potamogeton #
prefix=potamogeton
#SLURM_ARRAY_TASK_ID=21

####constants############
DATA=$HOME/projects/rbge/zedchen/barcoding/potamogeton_20250714/results/qc2_fastp/
#==========================================================================================================================================


#subdirectories
REF=$WORKDIR/refs
RESULT1=$WORKDIR/results/01_clean_reads
RESULT2=$WORKDIR/results/02_captus_assembly
RESULT3=$WORKDIR/results/03_captus_extract

#make directories
function setup_dir {

mkdir $WORKDIR
mkdir $WORKDIR/results
mkdir $WORKDIR/refs


}
#USAGES
#=============================================
setup_dir
download_all_ref $REF


}

main


