# RNA-seq public dataset - Analysis log

## Dataset

- Accession : GSE133206
- Organisme : Homo sapiens
- Type : RNA-seq paired-end
- Nombre d'échantillons : 2
- Source : NCBI GEO
- Échantillons sélectionnés :
  - SRR9588748 / GSM3902321 : lung cancer
  - SRR9588749 / GSM3902322 : normal lung

## Données brutes

- Outils de téléchargement : `prefetch` + `fastq-dump`
- Format : FASTQ.gz
- Emplacement : `data/raw/`
- Compression : fichiers FASTQ compressés pour réduire significativement l'espace disque.
- Données paired-end : deux fichiers FASTQ par échantillon (`_1` et `_2`).

## Métadonnées SRA

- Source : NCBI SRA
- Fichier récupéré : `data/metadata/sra/sra_metadata.xml`
- Méthode de récupération : NCBI Entrez E-utilities (`efetch.fcgi`)
- Protocole de préparation de librairie : NEBNext Ultra Directional RNA Library Prep (selon les informations de protocole consultées).
- Orientation : protocole directionnel.
- Méthode de sélection/enrichissement de l'ARN : à vérifier dans les métadonnées SRA.

## Génome de référence et index

- Génome : Homo sapiens (GRCh38)
- Annotation : GENCODE v50, primary assembly
- Fichier d'annotation : `gencode.v50.primary_assembly.annotation.gtf`
- Emplacement : `genome/annotation/`
- Index : STAR pré-construit
- Source de l'index : dépôt officiel STAR sur GitHub (version GRCh38).
- Version STAR de l'index : 2.7.4a
- Utilisation : alignement RNA-seq avec STAR.
- Justification : contraintes matérielles (16 Go RAM), index non généré localement.
- Compatibilité des noms de chromosomes : vérifiée entre l'index STAR, les BAM et le fichier GTF.

## Contrôle qualité

### FastQC / MultiQC

- Per base sequence quality : OK
- Per sequence quality scores : OK
- Per base sequence content : biais sur les 10 premières bases (considéré comme compatible avec les biais observés en RNA-seq).
- Per sequence GC content : distribution principale avec un léger second pic GC-rich.
- Adapter content : OK
- Décision : pas de trimming nécessaire pour l'instant.

## Trimming / Nettoyage

- Outils envisagés : Trim Galore! (qualité Q20), Cutadapt.
- Statut : non appliqué (qualité jugée satisfaisante après QC).

## Alignement

- Outil : STAR
- Mode : alignement RNA-seq paired-end.
- Lecture des FASTQ.gz : décompression à la volée (`--readFilesCommand zcat`).
- Sortie STAR : BAM non trié (`Unsorted`).
- Tri réalisé ensuite avec samtools.
- Référence : index STAR GRCh38 pré-construit.

### Résultats STAR

**SRR9588748 - Lung cancer**

- Nombre de reads en entrée : 80 627 250
- Longueur moyenne des reads : 300 bp
- Reads alignés de manière unique : 70 561 109 (87,52 %)
- Reads alignés sur plusieurs loci : 6 282 486 (7,79 %)
- Reads non alignés car trop courts : 3 404 530 (4,22 %)
- Taux de mismatch par base : 0,14 %
- Reads chimériques : 0

**SRR9588749 - Normal lung**

- Nombre de reads en entrée : 69 155 788
- Longueur moyenne des reads : 300 bp
- Reads alignés de manière unique : 63 029 942 (91,14 %)
- Reads alignés sur plusieurs loci : 2 175 220 (3,15 %)
- Reads non alignés car trop courts : 3 833 641 (5,54 %)
- Taux de mismatch par base : 0,15 %
- Reads chimériques : 0

### Interprétation

- Les deux échantillons présentent de bons taux d'alignement unique.
- L'échantillon tumoral présente un taux d'alignement unique inférieur à l'échantillon normal.
- Le taux de multi-mapping est également plus élevé dans l'échantillon tumoral.
- Ces différences seront à garder à l'esprit lors de l'interprétation des résultats de quantification.

## Tri BAM

- Outil : samtools
- Étape réalisée :
  - Tri des BAM par coordonnées génomiques (`samtools sort`).
- Fichiers triés :
  - `results/star/SRR9588748Aligned.sortedByCoord.out.bam`
  - `results/star/SRR9588749Aligned.sortedByCoord.out.bam`
- Étape à venir :
  - Indexation BAM (`samtools index`) si nécessaire pour visualisation ou analyses ultérieures.

## Quantification

- Outil : featureCounts
- Version : 2.1.1
- Annotation : GENCODE v50 primary assembly.
- Mode : paired-end (`-p --countReadPairs`).
- Orientation : reverse-stranded (`-s 2`).
- Identifiant utilisé pour regrouper les comptages : `gene_id`.
- Deux stratégies de quantification ont été réalisées.

### 1. Quantification au niveau des exons

Paramètres principaux :

- `-t exon` : comptage des fragments associés aux exons.
- `-g gene_id` : regroupement des exons par identifiant de gène.
- Les fragments multi-mappés et les fragments ambigus ne sont pas comptabilisés.

Fichier de sortie :

`results/featureCounts/gene_counts_exons.txt`

Résumé des résultats :

| Statut | Cancer (SRR9588748) | Normal (SRR9588749) |
|---|---:|---:|
| Assigned | 38 289 603 (39,0 %) | 40 511 158 (57,9 %) |
| Unassigned_MultiMapping | 27 588 198 (28,1 %) | 6 993 375 (10,0 %) |
| Unassigned_NoFeatures | 28 604 933 (29,2 %) | 16 637 330 (23,8 %) |
| Unassigned_Ambiguity | 3 666 573 (3,7 %) | 5 881 454 (8,4 %) |

Les autres catégories d'exclusion sont nulles dans les deux échantillons.

### 2. Quantification au niveau des corps complets des gènes

Paramètres principaux :

- `-t gene` : comptage des fragments associés aux régions annotées comme gènes dans le GTF.
- `-g gene_id` : regroupement par identifiant de gène.
- Les régions introniques comprises dans les annotations de gènes peuvent ainsi être prises en compte.
- Les fragments multi-mappés et les fragments ambigus ne sont pas comptabilisés.

Fichier de sortie :

`results/featureCounts/gene_counts_full_gene_bodies.txt`

Résumé des résultats :

| Statut | Cancer (SRR9588748) | Normal (SRR9588749) |
|---|---:|---:|
| Assigned | 59 030 534 (60,2 %) | 48 309 835 (69,0 %) |
| Unassigned_MultiMapping | 27 588 198 (28,1 %) | 6 993 375 (10,0 %) |
| Unassigned_NoFeatures | 3 739 989 (3,8 %) | 5 265 305 (7,5 %) |
| Unassigned_Ambiguity | 7 790 586 (7,9 %) | 9 454 802 (13,5 %) |

Les autres catégories d'exclusion sont nulles dans les deux échantillons.

### Comparaison et interprétation

- Le comptage sur les corps complets des gènes augmente le taux d'assignation par rapport au comptage exonique.
- Cette augmentation est particulièrement marquée dans l'échantillon tumoral.
- Une partie des fragments non assignés aux exons se situe donc dans des régions couvertes par les annotations de gènes.
- Ces fragments peuvent notamment provenir de régions introniques, de transcrits non codants ou d'ARN pré-messagers non épissés.
- Cette comparaison ne permet toutefois pas, à elle seule, de déterminer précisément l'origine des fragments intragéniques.

Les deux matrices sont conservées :
- `gene_counts_exons.txt` : matrice destinée à l'analyse classique de l'expression génique.
- `gene_counts_full_gene_bodies.txt` : matrice complémentaire pour l'exploration des régions complètes des gènes.

## Environnement

- Gestion : Conda / Mamba
- Environnement : `rnaseq`
- Python : 3.10
- Outils principaux :
  - FastQC
  - MultiQC
  - STAR
  - samtools
  - Subread / featureCounts
  - R / DESeq2 (à installer et utiliser pour la suite).

## Workflow prévu

1. Téléchargement des données (SRA -> FASTQ.gz).
2. Récupération des métadonnées SRA.
3. Contrôle qualité (FastQC - MultiQC).
4. Trimming si nécessaire (Trim Galore!, Cutadapt).
5. Alignement STAR sur génome humain GRCh38 indexé.
6. Tri BAM avec samtools.
7. Quantification avec featureCounts :
   - comptage exonique ;
   - comptage complémentaire sur les corps complets des gènes.
8. Préparation et annotation de la matrice de comptage.
9. Normalisation et exploration de l'expression avec R / DESeq2.
10. Visualisation : PCA, heatmap, MA plot et graphiques d'expression.

**Limite de l'étude :** un seul échantillon est disponible par condition (cancer et normal). Une comparaison exploratoire des niveaux d'expression est possible, mais l'absence de réplicats biologiques ne permet pas une analyse statistique robuste de l'expression différentielle.
