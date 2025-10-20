#!/bin/bash

eval "$(conda shell.bash hook)"
 

MASTER_ROUTE=$1
analysis=$2
reference_fasta=$3



trimmed_dir=$(echo "/group/soranzo/manuel.tardaguila/2025_hESC_Mono_FOXP1_Bulk/RITM0031452/251010_VH01242_108_AAHGVWKM5/fastq_trimmed/")




output_dir=$(echo "$MASTER_ROUTE""$analysis""/")

mkdir -p $output_dir

Log_files=$(echo "$output_dir""/""Log_files/")


mkdir -p $Log_files





sample_array=$(echo 'MCO_01375,MCO_01376,MCO_01377,MCO_01378,MCO_01379,MCO_01380')
equivalence_array=$(echo 'S1,S2,S3,S4,S5,S6')
genotype_array=$(echo 'wt_1,wt_2,wt_3,rs35592432_1,rs35592432_2,rs35592432_3')

sample_array=$(echo 'MCO_01376,MCO_01377,MCO_01378,MCO_01379,MCO_01380')
equivalence_array=$(echo 'S2,S3,S4,S5,S6')
genotype_array=$(echo 'wt_2,wt_3,rs35592432_1,rs35592432_2,rs35592432_3')


a=($(echo "$sample_array" | tr "," '\n'))
b=($(echo "$equivalence_array" | tr "," '\n'))
c=($(echo "$genotype_array" | tr "," '\n'))

declare -a arr

array_2_length=${#a[@]}

for (( i=0; i<${array_2_length}; i=i+1 ));
do

    sample_array_sel=${a[$i]}
    echo "$sample_array_sel"

    prefix=$(echo "$output_dir""$sample_array_sel""_")



    equivalence_sel=${b[$i]}

    echo "$equivalence_sel"

    genotype_sel=${c[$i]}

    echo "$genotype_sel"

    raw_sample=$(echo "$sample_array_sel""_""$equivalence_sel""_""L001")

    echo "1 $raw_sample"

    r1_TRIMMED=$(echo "$trimmed_dir""$raw_sample""_R1_001.fastq.gz")

    r2_TRIMMED=$(echo "$trimmed_dir""$raw_sample""_R2_001.fastq.gz")

    echo "R1: $r1_TRIMMED"
    echo "R2: $r2_TRIMMED"

    ################## STAR alingment  #######################################################################################

     type=$(echo "$sample_array_sel""_STAR_alingment")
     outfile_STAR_alingment=$(echo "$Log_files""outfile_1_""$type"".log")
     touch $outfile_STAR_alingment
     echo -n "" > $outfile_STAR_alingment
     name_STAR_alingment=$(echo "$type""_job")
     seff_name=$(echo "seff""_""$type")

     processors=$(echo '8')
     mem=$(echo '4096')
     total_memory=$(echo "scale=0; ($mem / 1) * $processors" | bc)
     total_memory=$(echo "$total_memory""M")

     echo "$total_memory"

    myjobid_STAR_alingment=$(sbatch --job-name=$name_STAR_alingment --output=$outfile_STAR_alingment --partition=cpuq --time=24:00:00 --nodes=1 --ntasks-per-node=$processors --mem-per-cpu=$mem --parsable --wrap="module load STAR/2.7.10a && STAR  \
    							    				 		  		  	    				  		      --runMode alignReads \
                                                                                                                                                                                      --genomeDir $reference_fasta \
                                                                                                                                                                                      --readFilesIn $r1_TRIMMED $r2_TRIMMED \
    																						      --runThreadN $processors \
    																						      --outFileNamePrefix $prefix \
    																						      --quantMode TranscriptomeSAM \
    																						      --outSAMtype BAM SortedByCoordinate \
    																						      --outSAMattributes NH HI AS nM \
    																						      --readFilesCommand zcat")

    myjobid_seff_STAR_alingment=$(sbatch --dependency=afterany:$myjobid_STAR_alingment --open-mode=append --output=$outfile_STAR_alingment --job-name=$seff_name --partition=cpuq --time=24:00:00 --nodes=1 --ntasks-per-node=1 --mem-per-cpu=128M --parsable --wrap="seff $myjobid_STAR_alingment >> $outfile_STAR_alingment")


     ################## rsem_step  #######################################################################################

     type=$(echo "$sample_array_sel""_rsem_step")
     outfile_rsem_step=$(echo "$Log_files""outfile_2_""$type"".log")
     touch $outfile_rsem_step
     echo -n "" > $outfile_rsem_step
     name_rsem_step=$(echo "$type""_job")
     seff_name=$(echo "seff""_""$type")

     processors=$(echo '16')
     mem=$(echo '4096')
     total_memory=$(echo "scale=0; ($mem / 1) * $processors" | bc)
     total_memory=$(echo "$total_memory""M")

     echo "$total_memory"

     path_to_rsem_ref="/scratch/manuel.tardaguila/rsem_Ref/hg38_rsem"
     input_bam=$(echo "$prefix""Aligned.toTranscriptome.out.bam")
     sample_quant=$(echo "$sample_array_sel""_""Quant")
     rsem_dir=$(echo "$output_dir""$prefix""rsem_quantification""/")

     mkdir $rsem_dir

     # --dependency=afterany:$myjobid_STAR_alingment

     myjobid_rsem_step=$(sbatch --dependency=afterany:$myjobid_STAR_alingment --job-name=$name_rsem_step --output=$outfile_rsem_step --partition=cpuq --time=24:00:00 --nodes=1 --ntasks-per-node=$processors --mem-per-cpu=$mem --parsable --wrap="conda run -p /home/manuel.tardaguila/conda_envs/rsem rsem-calculate-expression --num-threads $processors --paired-end --alignments --temporary-folder $rsem_dir $input_bam $path_to_rsem_ref $sample_quant")
     

    myjobid_seff_rsem_step=$(sbatch --dependency=afterany:$myjobid_rsem_step --open-mode=append --output=$outfile_rsem_step --job-name=$seff_name --partition=cpuq --time=24:00:00 --nodes=1 --ntasks-per-node=1 --mem-per-cpu=128M --parsable --wrap="seff $myjobid_rsem_step >> $outfile_rsem_step")





done


