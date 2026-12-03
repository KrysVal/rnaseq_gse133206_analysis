#!/bin/bash

# Dossier du projet sur le SSD
PROJECT_DIR="/media/krys/VERBATIM/rnaseq-public"

# Dossier génome STAR indexé
STAR_INDEX="/media/krys/VERBATIM/rnaseq-public/genome"

# Nombre de threads pour FastQC et STAR
THREADS=4

# Crée le dossier du projet s'il n'existe pas et se place dedans
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR || { echo "Impossible d'accéder à $PROJECT_DIR"; exit 1; }

# Dossier génome STAR indexé
mkdir -p genome	

# Crée les dossiers si pas déjà existants
mkdir -p data/raw
mkdir -p data/raw/tmp
mkdir -p data/fastqc
mkdir -p results/multiqc
mkdir -p results/star
mkdir -p tmp_samtools
mkdir -p workflow

# Télécharger l'index pré-construit si nécessaire
GENOME_URL="https://github.com/alexdobin/STAR/releases/download/2.7.10a/STAR_genome_GRCh38.tar.gz"

f [ ! "$(ls -A genome)" ]; then
    echo "Downloading STAR index..."
    wget -O genome/star_index.tar.gz $GENOME_URL
    echo "Extracting STAR index..."
    tar -xzf genome/star_index.tar.gz -C genome/star_index --strip-components=1
    rm genome/star_index.tar.gz
else
    echo "STAR index already exists, skipping download."
fi



# Lire le fichier des SRR
while read SRR; do
    echo "=============================="
    echo "Processing $SRR"
    echo "=============================="

    # 1 Prefetch
    echo "[1/6] Prefetch $SRR..."
    prefetch $SRR -O data/raw/tmp/

    # 2 fastq-dump
    echo "[2/6] Converting SRA to FASTQ.gz..."
    fastq-dump --split-files --gzip data/raw/tmp/$SRR/$SRR.sra -O data/raw/

    # 3 Cleanup SRA temporaire
    echo "[3/6] Removing temporary SRA..."
    if [ -d data/raw/tmp/$SRR ]; then
        rm -rf data/raw/tmp/$SRR
    fi

    # 4 FastQC
    echo "[4/6] Running FastQC..."
    fastqc data/raw/${SRR}_*.fastq.gz -o data/fastqc -t $THREADS

    # 5 STAR alignment (BAM non trié)
    echo "[5/6] Running STAR alignment..."
    STAR \
        --runThreadN $THREADS \
        --genomeDir $STAR_INDEX \
        --readFilesIn data/raw/${SRR}_1.fastq.gz data/raw/${SRR}_2.fastq.gz \
        --readFilesCommand zcat \
        --outFileNamePrefix results/star/${SRR}_ \
        --outSAMtype BAM Unsorted

    # 6 Tri BAM avec samtools sort
    echo "[6/6] Sorting BAM..."
    mkdir -p tmp_samtools/$SRR
    samtools sort \
        -@ $THREADS \
        -m 1G \
        -T tmp_samtools/$SRR \
        -o results/star/${SRR}Aligned.sortedByCoord.out.bam \
        results/star/${SRR}_Aligned.out.bam

    echo "[Done] $SRR processing complete."
done < samples.txt

# MultiQC sur FastQC
echo "Generating MultiQC report..."
multiqc data/fastqc -o results/multiqc

echo "Pipeline finished for all samples!"
