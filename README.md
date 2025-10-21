# 1. Create the indexed reference


$ sbatch ~/Scripts/sbatch/16_STAR_indexer_bul_rnaseq.sh /scratch/manuel.tardaguila/STAR_indexed_genome/ /scratch/manuel.tardaguila/GRCH38_ensembl/Homo_sapiens.GRCh38.dna.primary_assembly.fa /scratch/manuel.tardaguila/gencode.v49.primary_assembly.annotation_no_chr.gtf


# 2. Rsem prepare reference

sbatch ~/Scripts/sbatch/17_rsem_prepare_reference.sh \
    /scratch/manuel.tardaguila/rsem_Ref \
    /scratch/manuel.tardaguila/GRCH38_ensembl/Homo_sapiens.GRCh38.dna.primary_assembly.fa \
    /scratch/manuel.tardaguila/gencode.v49.primary_assembly.annotation_no_chr.gtf \
    hg38_rsem

# 3. Align and rsem quantify per read

$ bash ~/Scripts/Wraper_scripts/197_STAR_rsem_2025_hESC_Mono_FOXP1_Bulk.sh /scratch/manuel.tardaguila/2025_hESC_Mono_FOXP1_Bulk/ STAR_rsem /scratch/manuel.tardaguila/STAR_indexed_genome/

# 5. MPI ATU

$ bash ~/Scripts/Wraper_scripts/198_HPC_DTU.sh /group/soranzo/manuel.tardaguila/ 2025_hESC_Mono_FOXP1_Bulk

# 6. DE analysis

---> Jupyter notebook: DE_DESeq2.ipynb

# 7. DTU graphs

---> Jupyter notebook: DTU_graphs.ipynb

#8. Figure

---> Jupyter notebook: Figure_reviewer_2_rs35592432.ipynb