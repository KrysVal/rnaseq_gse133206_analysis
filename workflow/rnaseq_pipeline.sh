#!/bin/bash

# Crée les dossiers si pas déjà existants
mkdir -p data/raw
mkdir -p data/raw/tmp
mkdir -p data/fastqc
mkdir -p results/multiqc
mkdir -p workflow

# Lire le fichier des SRR
while read SRR; do
    echo "Processing $SRR"

    # Étape 1 : téléchargement temporaire avec prefetch
    prefetch $SRR -O data/raw/tmp/

    # Étape 2 : conversion en FASTQ.gz avec fastq-dump
    fastq-dump --split-files --gzip data/raw/tmp/$SRR/$SRR.sra -O data/raw/

    # Étape 3 : suppression du SRA temporaire
    rm -rf data/raw/tmp/$SRR

    # Étape 4 : FastQC sur les fichiers FASTQ.gz
    fastqc data/raw/${SRR}_*.fastq.gz -o data/fastqc -t 4

done < samples.txt

# Étape 5 : MultiQC pour un résumé global
multiqc data/fastqc -o results/multiqc

