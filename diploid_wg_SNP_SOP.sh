#!/bin/bash
#SBATCH --job-name="diploid SNPs FILTERING"
#SBATCH --export=ALL
#SBATCH --partition=short
#SBATCH --cpus-per-task=8
#SBATCH --array=2-1374
#SBATCH --mem=200K

#list of tetraploid samples:
#35,52,63,67,78,109,129,28,33,79,80,118,31,68,74,85,86,40,64,70,71,72,48,73,91,92,93,94,116,23,59,62,95,24,34,41,47,77,117,133,115,100,101,102,103
#list of diploid samples:
#21,22,25,26,27,29,30,32,36,37,39,42,43,44,49,50,51,53,54,55,56,57,58,60,61,65,69,76,81,82,83,84,87,90,97,98,99,104,106,107,114,115,120,121

function display_run_time {

SECONDS=$1
FUNCTION=$2

hours=$((SECONDS / 3600))
minutes=$(( (SECONDS % 3600) / 60 ))
seconds=$((SECONDS % 60))
printf "%s -- Duration: %02d:%02d:%02d\n" $FUNCTION $hours $minutes $seconds
}

#STEP 0: SUBSAMPLING
function subsampling {

INDIR=$1
OUTDIR=$2
SUBSAMPLE=$3

#PARSE
sub=$(grep "${prefix}_${SLURM_ARRAY_TASK_ID}," $SUBSAMPLE|cut -d ',' -f 3)
frac=$(grep "${prefix}_${SLURM_ARRAY_TASK_ID}," $SUBSAMPLE|cut -d ',' -f 4)
echo $sub $frac

#SUBSAMPLING
seqtk sample -s 10 ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz $frac > ${OUTDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq
seqtk sample -s 10 ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz $frac > ${OUTDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq

#COMPRESS
gzip ${OUTDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq
gzip ${OUTDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq
echo "DONE SUBSAMPLING ${prefix}_${SLURM_ARRAY_TASK_ID}"
}

#STEP1: Indexing
#ENV: snps
function chrom_index {

REFDIR=$1
FASTA=$2
IDX=$3

cd $REFDIR
bowtie2-build -f $FASTA $IDX

}

#STEP2: MAPPING
function chrom_map {

INDIR=$1
IDX=$2
OUTDIR=$3

echo 'RUNNING BOWTIE2 MAPPING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
bowtie2-align-s --wrapper basic-0 \
                -x $IDX \
                -1 ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz \
                -2 ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz \
                -p 20 \
                -N 0 \
                -L 20 \
                --threads 8 \
                --phred33 \
                --sensitive-local \
                --no-discordant \
                --no-unal \
                --time \
                --rg-id ${prefix}_${SLURM_ARRAY_TASK_ID} \
                --rg SM:${prefix}_${SLURM_ARRAY_TASK_ID} \
                --rg PL:'ILLUMINA' |\
                samtools view -Sbh -F 4 -f 3 -@ 8|\
                samtools sort -@ 8 -o $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam
#-q 30 is way too stringent
# --no-mixed #not allowing one in pair to be unmapped is too stringent
echo 'RUNNING SAMTOOLS INDEXING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
samtools index $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam

echo 'RUNNING SAMTOOLS COVERAGE ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
samtools coverage $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam > $SORTED/${prefix}_${SLURM_ARRAY_TASK_ID}_depth.txt
}

function bwa_map {

INDIR=$1
REF=$2
OUTDIR=$3

echo 'RUNNING BWA MAPPING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
echo "${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz"
echo "${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz"

bwa mem $REF \
        ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz \
        ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz \
        -t 8 \
        -k 20 \
        -R "@RG\tID:${prefix}_${SLURM_ARRAY_TASK_ID}\tSM:${prefix}_${SLURM_ARRAY_TASK_ID}\tLB:${prefix}_${SLURM_ARRAY_TASK_ID}\tPL:ILLUMINA" \
 | samtools view -Sbh -F 4 -f 3 -q 10 -@ 8 \
 | samtools sort  -@ 8 -o $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam -

#INDEX
#echo 'RUNNING SAMTOOLS INDEXING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
samtools index $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam

#only paired mapped reads with q>30/TOO HIGH, JUST USE Q10
}

#CHECK THE IDENTITY OF UNMAPPED READS
function unmapped_check {

INDIR=$1
REF=$2
OUTDIR=$3

echo 'RUNNING BWA MAPPING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
echo "${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz"
echo "${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz"

#bwa mem $REF ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R1.fq.gz  ${INDIR}/${prefix}_${SLURM_ARRAY_TASK_ID}_R2.fq.gz  -t 8  -k 20 |samtools view -Sbh -@ 8 -o $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.all.bam

#COLLECT UNMAPPED READS
echo 'EXTRACTING UNMAPPED READS FROM' ${prefix} ${SLURM_ARRAY_TASK_ID}
#samtools view $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.all.bam -Sbh -f 4 -q 30 -@ 8 |
#samtools view $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.unmapped.bam -Sbh -f 4 -f 3 -@ 8| samtools fastq -1 $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}_unmapped_R1.fq.gz -2 $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}_unmapped_R2.fq.gz -c 9
#ASSEMBLY
spades.py --only-assembler -1 $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}_unmapped_cleaned_R1.fq.gz -2 $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}_unmapped_cleaned_R2.fq.gz -o $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID} --careful -t 8 -m32
#echo 'RUNNING SAMTOOLS INDEXING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
}

#a patch
function index_bam {

OUTDIR=$1

echo 'RUNNING SAMTOOLS INDEXING ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
samtools index $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam

echo 'RUNNING SAMTOOLS COVERAGE ON' ${prefix} ${SLURM_ARRAY_TASK_ID}
samtools coverage $OUTDIR/${prefix}_${SLURM_ARRAY_TASK_ID}.sorted.bam > $SORTED/${prefix}_${SLURM_ARRAY_TASK_ID}_depth.txt

}



#STEP3: SNP calling : 
function snp_calling {

bamlist=$1
OUTDIR=$2
REF=$3
NAME=$4

echo 'calling SNPs' $NAME

#set up max DP
SAMPLE_COUNT=$(wc -l samples.tsv|cut -f 1 -d ' ')
MAX_DP=$((SAMPLE_COUNT * 60))

#ls $INDIR/${prefix}*sorted.bam > bamlist.txt #need to change back to sorted.bam
bcftools mpileup -Ou -f $REF --bam-list $bamlist --threads 80 \
                 --annotate INFO/AD,FORMAT/DP,FORMAT/AD \
 |   bcftools call -Ou -mv \
 |   bcftools +fill-tags -- -t AC,AN,AF,MAF,HWE  \
 |   bcftools filter   -e "QUAL<30 || INFO/DP > $MAX_DP" \
 |   bcftools filter   -i 'INFO/AC[1] >= 4' \
 |   bcftools filter   -i 'COUNT(FMT/DP<5) <= 2' \
 |   bcftools filter   -e 'INFO/MAF[0] < 0.01'  \
 |   bcftools filter   -e 'INFO/MQ < 30'  \
 |   bcftools filter   -e 'INFO/VDB < 0.1'  -Oz -o $OUTDIR/${NAME}.flt3.vcf.gz

bcftools index $OUTDIR/${NAME}.flt3.vcf.gz -f

#Allele frequency bounds - remove very rare/very common SNPs

#Quality/Depth ratio - normalized quality score

#Genotype quality filter - GQ < 20

#Minor allele count - require at least 2 samples with alt allele
#SAP=Strand bias p-value (Phred-scaled)
#RPP = Read Placement Probability for alternate allele (Phred-scaled)
#INFO/AC[1] >= 4: include allele >=4 copies: assume 1 copy per sample, at least one copy to be present in all samples of one species)

}

#STEP4: SNP filtering
function filter_vcf {

INDIR=$1
OUTDIR=$2
NAME=$3

# Prep: Filter SNPs using vcftools

vcftools --vcf $INDIR/${NAME}.flt1.vcf \
         --out $OUTDIR/${NAME}.tmp \
         --recode --recode-INFO-all \
         --minQ 30 \
         --max-missing 0.9 \
         --minDP 5 \
         --maxDP 18 \
         --min-alleles 2 \
         --max-alleles 2 \
         --hwe 0.05

# Then use bcftools for advanced INDEL filtering
bcftools view $OUTDIR/${NAME}.tmp.recode.vcf | \
bcftools filter \
    -e 'TYPE="indel" && (IDV<5 || IMF<0.25 || VDB<0.1)' \
    -Oz -o $OUTDIR/${NAME}.flt2.vcf.gz
    
#index
bcftools index $OUTDIR/${NAME}.flt2.vcf.gz

#PER CHROMOSOME
#vcftools --vcf /mnt/shared/scratch/zchen/Barcoding_km/SNP_potamogeton/results/02_VCFs/PUS_q10.flt1.vcf --chr 'ENA|OZ286224|OZ286224.1' --out /mnt/shared/scratch/zchen/Barcoding_km/SNP_potamogeton/results/02_VCFs/PUS_q10.flt2.chr1 --recode --recode-INFO-all          --minQ 20          --max-missing 0.9          --min-meanDP 5          --max-meanDP 30          --min-alleles 2          --max-alleles 2          --hwe 0.05

#-minDP 5 : at least 5 reads per sample, otherwise not well supported
#--maxDP: if coverage > 20 (normalized to 15), the site is likely to be paralog (or i should drop to 25? filtering is rather quick)
#I removed --mac 5, which requires allele count to be >=5. Allele count is simply the number of times that allele appears over all individuals at that site. this varies for sample size etc. 
#--max-alleles 2: no max allele
#--remove-indels: keep indels? you can remove it from the csv later
}

#a new filtering pipeline: same principle as the one for tetra
function bcftools_filter {

INVCF=$1
OUTDIR=$2
NAME=$3

#set up max DP
SAMPLE_COUNT=$(wc -l samples.tsv|cut -f 1 -d ' ')
MAX_DP=$((SAMPLE_COUNT * 60))

echo "Filtering diploid SNPs to tetraploid-like standards: $NAME"
    
     bcftools view $INVCF -O u \
 |   bcftools +fill-tags -- -t AC,AN,AF,MAF,HWE  \
 |   bcftools filter   -e "QUAL<30 || INFO/DP > $MAX_DP" \
 |   bcftools filter   -i 'INFO/AC[1] >= 4' \
 |   bcftools filter   -i 'COUNT(FMT/DP<5) <= 2 && COUNT(FMT/DP>30) <= 1' \
 |   bcftools filter   -e 'INFO/MAF[0] < 0.01'  \
 |   bcftools filter   -e 'INFO/MQ < 30'  \
 |   bcftools filter   -e 'INFO/VDB < 0.1'  -Oz -o $OUTDIR/${NAME}.flt3.vcf.gz
    
    echo "Indexing filtered VCF..."
    bcftools index $OUTDIR/${NAME}.flt3.vcf.gz -f

}

function zip_vcf {

INDIR=$1
OUTDIR=$2
NAME=$3

#make a compressed and indexed version for bcftools view -r (region) later
cp $OUTDIR/${NAME}.flt2.recode.vcf $OUTDIR/${NAME}.flt2.vcf
bgzip $OUTDIR/${NAME}.flt2.recode.vcf
tabix -p vcf $OUTDIR/${NAME}.flt2.recode.vcf.gz
mv $OUTDIR/${NAME}.flt2.vcf $OUTDIR/${NAME}.flt2.recode.vcf
}



function extract_loci {

VCF=$1
OUTDIR=$2
NAME=$3
min_freq=$4


#./calculate_snp.freq.py specifi_SNPs \
./species_specific_allele.tetra.py specifi_SNPs \
        -v $VCF \
        -n $NAME \
        --min_freq $min_freq \
        -o $OUTDIR #output directory

}
#
#MAKING CONSENSUS SEQUENCES FROM VCF

function extract_consensus {

VCF=$1
REF=$2
WINDOWS=$3
OUTDIR=$4

# 1. SET UP PARAMETERS
GENE=$(cat $WINDOWS|sed -n "${SLURM_ARRAY_TASK_ID}p"|cut -f 1 -d ',')
NAME=$(cat $WINDOWS|sed -n "${SLURM_ARRAY_TASK_ID}p"|cut -f 2 -d ',')
START=$(cat $WINDOWS|sed -n "${SLURM_ARRAY_TASK_ID}p"|cut -f 3 -d ',')
END=$(cat $WINDOWS|sed -n "${SLURM_ARRAY_TASK_ID}p"|cut -f 4 -d ',')
REGION="ENA|${NAME}|${NAME}.1:${START}-${END}"

# 2. EXTRACT REGION
samtools faidx $REF "$REGION" > ${OUTDIR}/tmp.${GENE}_region_ref.fasta

# 3. List all samples in the VCF
SAMPLES=$(bcftools query -l $VCF)

# 4. Generate consensus for each sample
for SAMPLE in $SAMPLES; do
    TMP=$(echo $SAMPLE|rev|cut -f 1 -d '/'|rev);SAMPLE_NAME=${TMP/.sorted.bam/}
    echo "Processing $SAMPLE_NAME..."
    
    # Generate consensus for this sample
    samtools faidx $REF $REGION | bcftools consensus $VCF -s $SAMPLE -I -o ${OUTDIR}/tmp.${GENE}.${SAMPLE_NAME}.fasta
          
    # Add sample name to header
    sed -i "1s/^>.*/>${SAMPLE_NAME}/" ${OUTDIR}/tmp.${GENE}.${SAMPLE_NAME}.fasta
done

# 5. Combine all into one multi-FASTA
cat ${OUTDIR}/tmp.${GENE}*.fasta > ${OUTDIR}/${GENE}.fasta

rm ${OUTDIR}/tmp.${GENE}*
}

function rename_contigs {

INDIR=$1
OUTDIR=$2
CSV=$3

./rename_files.py rename_contig -i $INDIR --infile gene_${SLURM_ARRAY_TASK_ID}.fasta --fcsv $CSV -o $OUTDIR
}

function iqtree_per_gene {

INDIR=$1
OUTDIR=$2

mkdir $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}
cp $INDIR/gene_${SLURM_ARRAY_TASK_ID}.fasta $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}
#remove bad taxa (sample is bad) 'repens' and other all gap contigs
./remove_taxa.py $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}/gene_${SLURM_ARRAY_TASK_ID}.fasta #in this case 'repens' does not exist, just remove all gap is good enough 
#remove the outliers from an alignment
./remove_highlyhetero.py $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}/gene_${SLURM_ARRAY_TASK_ID}.fasta $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}/gene_${SLURM_ARRAY_TASK_ID}.fasta -t 0.4 -m majority 
iqtree -s $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}/gene_${SLURM_ARRAY_TASK_ID}.fasta -bb 1000 -redo -safe
mv $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}/gene_${SLURM_ARRAY_TASK_ID}*treefile $OUTDIR
rm -rf $OUTDIR/gene_${SLURM_ARRAY_TASK_ID}
}

function run_astral {

INDIR=$1
OUTDIR=$2
cvg=$3 #can resolve >= xx phylogeny

echo 'running astral'
./count_mono.py gene_select -i $INDIR -o $OUTDIR --cvg $cvg
#create astral phylogeny with selected genes
java -jar $astral -i $OUTDIR/rsl_${cvg}genes.in.treefile -o $OUTDIR/rsl_${cvg}genes.out.treefile 2>out.log

}

#EXECUTION=================================================================================================================================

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
SUBSAMPLE=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/subsampling.csv
TETRASUBSAMPLE=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/subsampling_tetraploids.csv
#bcftools=$HOME/apps/manual/bcftools-1.22/bcftools #somehow it's broken and i had to install bcftools from source
astral=$HOME/apps/manual/ASTRAL/astral.5.7.8.jar 
REF=$WORKDIR/refs
Ptri=$REF/P_trichoides_chromosome.fasta #~50% alignment rate
Ppus=$REF/Ppusillus.chromosome.fasta #
bamlist1=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/bamlist_TRI.txt
bamlist2=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/bamlist_PUS.txt
diploid_bamlist_tri=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/TRI_bamlist_diploid.txt
exclude=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/exclude.txt
min_freq=90
NAME=/mnt/shared/projects/rbge/zedchen/barcoding/potamogeton_20250714/SNP_scripts/sample_sp.csv

#==========================================================================================================================================


#subdirectories
RESULT0=$WORKDIR/results/00_subsampling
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
mkdir $RESULT0
mkdir $RESULT1
mkdir $RESULT1/TRI_bwa
mkdir $RESULT1/PUS_bwa
mkdir $RESULT2
mkdir $RESULT3
mkdir $RESULT4
mkdir $RESULT5
}

setup_dir #WILL NOT OVERWRITE DIR, JUST LEAVE IT
#SLURM_ARRAY_TASK_ID=21

#REFERENCE CURATION
#./process_ref.py $REF $REF

#===========================================================
#STEP 0: SUBSAMPLING ARRAY, MEM=3G
SECONDS=0
#subsampling $DATA $RESULT0 $SUBSAMPLE
display_run_time $SECONDS SUBSAMPLE

#===========================================================
#STEP_1: INDEXING: SINGLE
function master_index {

chrom_index $REF $Ptri TRI
chrom_index $REF $Ppus PUS
#INDEXING: BWA
bwa index $Ptri
bwa index $Ppus
}

SECONDS=0
#master_index
display_run_time $SECONDS SUBSAMPLE

#===========================================================
#STEP_2: MAPPING: ARRAY-SAMPLE 21-126
#mem=6G (according to mem report: <=4.5G)
function master_map {

#BWA-MEM
bwa_map $RESULT0 $Ptri $RESULT1/TRI_bwa
#bwa_map $RESULT0 $Ppus $RESULT1/PUS_bwa
#BT2
#chrom_map $DATA $REF/TRI $RESULT1/TRI #~50% alignment rate
#chrom_map $DATA $REF/PUS $RESULT1/PUS #~50% alignment rate
}

SECONDS=0
#master_map
#unmapped_check $RESULT0 $Ppus $RESULT1/PUS_bwa #ENV: salix
display_run_time $SECONDS MAPPING

#===========================================================
#STEP_3: SNP CALLING: SINGLE, 36G
#PROCESS BAM FILES TO REMOVE BAD SAMPLES:
function master_call {

ls $RESULT1/TRI_bwa/*sorted.bam -1| grep -v -f exclude.txt > $bamlist1 #run this when the excluding file is changed
ls $RESULT1/PUS_bwa/*sorted.bam -1| grep -v -f exclude.txt > $bamlist2

##PUS
SECONDS=0
#snp_calling $bamlist2 $RESULT2 $Ppus PUS_q10
display_run_time $SECONDS SNP_CALLING
#
SECONDS=0
#filter_vcf $RESULT2 $RESULT2 pus
display_run_time $SECONDS SNP_FILTERING

#TRI
SECONDS=0
snp_calling $diploid_bamlist_tri $RESULT2 $Ptri TRI_q10
display_run_time $SECONDS SNP_CALLING
#
SECONDS=0
#filter_vcf $RESULT2 $RESULT2 TRI
display_run_time $SECONDS SNP_FILTERING
}

#master_call

#bcftools_filter $RESULT2/TRI_q10.flt1.vcf $RESULT2 TRI_q10 #this is the new filter doing very much the same as the tetra filter

#===========================================================
#STEP 4: EXTRACTING SPECIES SPECIFIC SNPS
SECONDS=0
extract_loci $RESULT2/TRI_q10.flt3.vcf.gz $RESULT2/TRI_ $NAME $min_freq
#extract_loci $RESULT2/PUS_q10.flt2.recode.vcf $RESULT2/PUS_ $NAME $min_freq
display_run_time $SECONDS species_specific_SNPs

#STEP 5: FIND SNP ENRICHED REGIONS
#./species_specific_allele.py extract_ssSNP_regions -n $RESULT2/TRI_hq_specific_allele_GT_freq.csv -o $RESULT2/TRI_
#./species_specific_allele.py extract_ssSNP_regions -n $RESULT2/REP_hq_specific_allele_GT_freq.csv -o $RESULT2/PUS_

#STEP 4.2: CONVERT TO ZIP
#zip_vcf $RESULT2 $RESULT2 PUS_q10
#zip_vcf $RESULT2 $RESULT2 TRI_q10

#STEP_4: convert VCF to fasta: SINGLE
#./species_specific_allele.py vcf_to_fasta --csv $RESULT2/TRI_high_resolution_windows.csv -n $NAME -v $RESULT2/TRI_q10.flt2.recode.vcf.gz -o $RESULT3/TRI
#./species_specific_allele.py vcf_to_fasta --csv $RESULT2/PUS_high_resolution_windows.csv -n $NAME -v $RESULT2/REP.flt2.recode.vcf.gz -o $RESULT3/REP
#NEW METHOD IN ARRAY
#extract_consensus $RESULT2/TRI_q10.flt3.vcf.gz $Ptri $RESULT2/TRI_high_resolution_windows.csv $RESULT3/TRI

#STEP_6: IQTREE PER GENE:gene array: env=easy353 MEM=1G
#iqtree_per_gene $RESULT3/TRI $RESULT4/TRI #0-54
#iqtree_per_gene $RESULT3/REP $RESULT4/REP #0-71

#STEP_7: ASTRAL TREE: Run as single
function RUN_ASTRAL {

INDIR=$1
OUTDIR=$2

./count_mono.py process_treefiles -i $INDIR -o $OUTDIR
run_astral_all_genes $INDIR $OUTDIR SNPs_all_genes
run_astral $INDIR $OUTDIR 1 #get at least 1 genes for each mono taxa
run_astral $INDIR $OUTDIR 2 #get at least 2 genes for each mono taxa
}

#RUN_ASTRAL $RESULT4/TRI $RESULT5/TRI
#RUN_ASTRAL $RESULT4/PUS $RESULT5/PUS
 
}

main