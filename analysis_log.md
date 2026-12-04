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
- Protocole de préparation de librairie : NEBNext Ultra Directional RNA Library Prep.
- Méthode de sélection/enrichissement de l'ARN : déplétion de l'ARN ribosomal avec le kit Epicentre Ribo-Zero, selon le protocole décrit dans les métadonnées SRA.
- Orientation : protocole directionnel.
- La quantification a été réalisée en mode reverse-stranded (`-s 2`).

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
- Ces différences sont à prendre en compte lors de l'interprétation des résultats de quantification.

## Tri BAM

- Outil : samtools
- Étape réalisée : tri des BAM par coordonnées génomiques (`samtools sort`).
- Fichiers triés :
  - `results/star/SRR9588748Aligned.sortedByCoord.out.bam`
  - `results/star/SRR9588749Aligned.sortedByCoord.out.bam`
- Indexation BAM (`samtools index`) : non réalisée à ce stade ; pourra être ajoutée si nécessaire pour la visualisation ou des analyses ultérieures.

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

## Préparation de la matrice de comptage

La matrice destinée à l'analyse de l'expression a été construite à partir des résultats de la quantification exonique.

- Fichier source : `results/featureCounts/gene_counts_exons.txt`
- Identifiants : `Geneid` (identifiants GENCODE).
- Colonnes de comptage conservées : Cancer et Normal.
- Les gènes dont le comptage total est nul dans les deux échantillons ont été retirés.

Fichier produit :

`results/featureCounts/counts_matrix.tsv`

Résultat :
- 44 143 gènes conservés avec au moins un fragment comptabilisé.
- 34 798 gènes avec un comptage nul dans les deux échantillons ont été exclus.

## Normalisation et exploration de l'expression

### Normalisation DESeq2

- Environnement : R 4.4.3
- Package : DESeq2
- Méthode : facteurs de taille estimés avec `estimateSizeFactorsForMatrix()`.
- Matrice utilisée : comptages exonique au niveau des gènes.

Facteurs de normalisation obtenus :

| Échantillon | Facteur de taille |
|---|---:|
| Cancer | 1,087968 |
| Normal | 0,919145 |

Sommes des comptages normalisés :

| Échantillon | Somme des comptages normalisés |
|---|---:|
| Cancer | 35 193 698 |
| Normal | 44 074 827 |

Les comptages normalisés ont été calculés en divisant les comptages bruts par les facteurs de taille respectifs.

Fichiers produits :
- `results/featureCounts/counts_matrix.tsv`
- `results/plots/normalized_expression.tsv`

### Visualisation exploratoire

Un script R a été créé :

`workflow/R/expression_visualization.R`

Graphiques générés dans `results/plots/` :

- `expression_scatter.png` : comparaison des niveaux d'expression normalisés entre les deux échantillons, après transformation log2.
- `MA_plot.png` : représentation de la différence d'expression en fonction du niveau moyen d'expression.
- `top_variable_genes.png` : représentation des 30 gènes présentant les plus grands écarts d'expression observés entre les deux échantillons.

Ces graphiques sont exploratoires. Avec seulement deux échantillons, la dispersion statistique et la variabilité biologique ne peuvent pas être estimées de manière fiable.

## Annotation des gènes

Une table d'annotation a été extraite du fichier GENCODE v50.

- Source : `genome/annotation/gencode.v50.primary_assembly.annotation.gtf`
- Champs extraits :
  - `gene_id`
  - `gene_name`
  - `gene_type`

Fichier produit :

`results/annotation/gene_annotation.tsv`

Les informations d'annotation ont ensuite été fusionnées avec la matrice d'expression normalisée.

Fichier produit :

`results/annotation/annotated_expression.tsv`

Colonnes principales :
- `Geneid`
- `Cancer`
- `Normal`
- `Log2_expression_difference`
- `Average_expression`
- `Gene_name`
- `Gene_type`

La différence d'expression correspond ici à la différence entre les valeurs log2 des comptages normalisés avec pseudocomptage de 1. Il ne s'agit pas d'un log2 fold change estimé par une analyse différentielle DESeq2.

## Exploration des gènes les plus différents

Une extraction des 30 gènes codant des protéines présentant les plus grandes différences absolues d'expression a été réalisée.

- Filtre : `Gene_type == "protein_coding"`.
- Classement : valeur absolue de `Log2_expression_difference`.
- Fichier produit : `results/annotation/top30_protein_coding.tsv`.

Plusieurs gènes présentent une expression normalisée nettement supérieure dans l'échantillon tumoral, notamment :
- `CLCA4`
- `SERPINB3`
- `DSG3`
- `CLCA2`
- `SERPINB4`
- `KRT14`
- `MMP13`
- `VTCN1`
- `LY6D`
- `CEACAM5`

Cette liste suggère notamment une différence de signature épithéliale entre les deux échantillons. Cette observation reste une piste exploratoire : elle ne permet pas de conclure à une signature tumorale ou à un sous-type histologique.

Plusieurs gènes présentent un comptage normalisé nul dans l'échantillon normal. Les différences observées doivent donc être interprétées avec prudence, notamment en raison de la transformation log2 avec pseudocomptage.

## Limites de l'analyse

- Un seul échantillon est disponible par condition (cancer et normal).
- Les différences observées sont descriptives et exploratoires.
- L'absence de réplicats biologiques ne permet pas d'estimer correctement la dispersion entre échantillons ni de réaliser une analyse statistique robuste de l'expression différentielle.
- Les différences d'assignation et de multi-mapping entre les deux échantillons peuvent influencer les résultats.
- Les résultats de quantification sur les corps complets des gènes ne constituent pas une mesure spécifique des transcrits introniques.
- Les différences d'expression observées ne permettent pas, à elles seules, d'établir une relation causale ou de caractériser précisément le sous-type tumoral.

## Environnement

- Gestion : Conda / Mamba
- Environnement : `rnaseq`
- Python : 3.10
- R : 4.4.3
- Package R : DESeq2
- Outils principaux :
  - FastQC
  - MultiQC
  - STAR
  - samtools
  - Subread / featureCounts
  - R
  - DESeq2

## Workflow réalisé

1. Téléchargement des données (SRA -> FASTQ.gz).
2. Récupération des métadonnées SRA.
3. Contrôle qualité (FastQC - MultiQC).
4. Trimming non appliqué, qualité jugée satisfaisante après QC.
5. Alignement STAR sur génome humain GRCh38 indexé.
6. Tri BAM avec samtools.
7. Quantification avec featureCounts :
   - comptage exonique ;
   - comptage complémentaire sur les corps complets des gènes.
8. Préparation de la matrice de comptage.
9. Normalisation exploratoire avec les facteurs de taille DESeq2.
10. Extraction et fusion des annotations GENCODE.
11. Visualisation exploratoire de l'expression.
12. Extraction des 30 gènes codant des protéines présentant les plus grands écarts observés.

## Étapes envisageables

- Vérification du type histologique de l'échantillon tumoral à partir des métadonnées GEO.
- Exploration des gènes les plus exprimés dans chaque échantillon.
- Analyse fonctionnelle des gènes présentant les plus grands écarts.
- PCA et heatmap, en gardant à l'esprit leur intérêt limité avec seulement deux échantillons.
- Analyse plus spécifique des régions introniques et exoniques si nécessaire.
- Finalisation du README et documentation du projet.
