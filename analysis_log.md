# RNA-seq public dataset - Analysis log

## Dataset 
- Accession : GSE133206
- Organisme : Homo sapiens
- Type : RNA-seq paired end
- Nombre d'echantillons : 2 
- Source : NCBI GEO

## Données brutes
- Outils de téléchargement : prefetch + fastq-dump
- Format : fastq.gz
- Emplacement : data/raw 

## Contrôle qualité
### Fastqc / Multiqc
- Per base sequence quality : ok
- Per sequence quality scores : ok
- Per base sequence content : biais sur les 10 premières bases, attendu en RNA-seq
- Per sequence GC content : distribution principale + léger second pic GC-rich
- Adapter content : ok
- Décision : pas de trimming

## Environnement 
- Gestion : Conda / Mamba 
- Environnement : rnaseq
- Python : 3.10
- Outils principaux : FastQC, STAR, samtools, DESeq2 

 
