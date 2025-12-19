# RNA-seq public dataset - Analysis log

## Dataset 
- Accession : GSE133206
- Organisme : Homo sapiens
- Type : RNA-seq paired-end
- Nombre d'echantillons : 2 
- Source : NCBI GEO

## Données brutes
- Outils de téléchargement : prefetch + fastq-dump
- Format : fastq.gz
- Emplacement : data/raw
- Compression : fichiers fastq compressés pour réduire significativement leur volume 

## Contrôle qualité
### Fastqc / Multiqc
- Per base sequence quality : ok
- Per sequence quality scores : ok
- Per base sequence content : biais sur les 10 premières bases, attendu en RNA-seq
- Per sequence GC content : distribution principale + léger second pic GC-rich
- Adapter content : ok
- Décision : pas de trimming nécessaire pour l'instant

## Trimming / Nettoyage 
- Outils envisagés : Trim Galore! (qualité Q20), Cutadapt

## Environnement 
- Gestion : Conda / Mamba 
- Environnement : rnaseq
- Python : 3.10
- Outils principaux : FastQC, multiqc, STAR, samtools, DESeq2 

## Workflow prévu 
1. Contrôle qualité fastqc - multiqc
2. Trimming si nécessaire (Trim Galore!, Cutadapt)
3. Alignement STAR sur génome humain GRCh38 indexé
4. Tri et indexation BAM avec Samtools 
5. Quantification avec featureCounts / Subread
6. Analyse différentielle DESeq2
7. Visualisation : PCA, heatmap, MA plot

 
