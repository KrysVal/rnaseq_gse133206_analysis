# RNA-seq public dataset - Analysis log

## Dataset 
- Accession : GSE133206
- Organisme : Homo sapiens
- Type : RNA-seq paired-end
- Nombre d'echantillons : 2 
- Source : NCBI GEO

## Données brutes
- Outils de téléchargement : prefetch + fastq-dump
- Format : FASTQ.gz
- Emplacement : data/raw/
- Compression : fichiers FASTQ compressés pour réduire significativement l'espace disque 

## Génome de référence et index 
- Génome : Homo sapiens (GRCh38)
- Annotation : GENCODE 
- Index : STAR pré-construit
- Source : Zenodo (communauté)
- Utilisation : alignement RNA-seq avec STAR 
- Justification : contraintes matérielles (16 Go RAM), index non généré localement 

## Contrôle qualité
### FastQC / MultiQC
- Per base sequence quality : ok
- Per sequence quality scores : ok
- Per base sequence content : biais sur les 10 premières bases (attendu en RNA-seq)
- Per sequence GC content : distribution principale + léger second pic GC-rich
- Adapter content : ok
- Décision : pas de trimming nécessaire pour l'instant

## Trimming / Nettoyage 
- Outils envisagés : Trim Galore! (qualité Q20), Cutadapt
- Statut : non appliqué (qualité jugée satisfaisante après QC)

## Alignement 
- Outil : STAR
- Mode : alignement RNA-seq paired-end 
- Lecture des FASTQ.gz : décompression à la volée (`--readFilesCommand zcat`)
- Sortie STAR : BAM non trié (`Unsorted`)
- Justification : réduction de l'espace disque et mémoire sur pc personnel 

## Tri BAM:
- Outil : samtools 
- Étape réalisée : 
	- Tri des BAM par coordonnées génomiques (`samtools sort`)
- Étape à venir : 
	- Indexation BAM (`samtools index`) si nécessaire pour visualisation ou analyses ultérieures

## Environnement 
- Gestion : Conda / Mamba 
- Environnement : rnaseq
- Python : 3.10
- Outils principaux : 
	- FastQC 
	- MultiQC
	- STAR
	- samtools
	- subread/featureCounts
	- R/DESeq2 

## Workflow prévu 
1. Téléchargement des données (SRA -> FASTQ.gz) 
2. Contrôle qualité (FastQC - MultiQC)
3. Trimming si nécessaire (Trim Galore!, Cutadapt)
4. Alignement STAR sur génome humain GRCh38 indexé
5. Tri BAM avec Samtools 
6. Quantification avec featureCounts / Subread
7. Analyse différentielle DESeq2
8. Visualisation : PCA, heatmap, MA plot
