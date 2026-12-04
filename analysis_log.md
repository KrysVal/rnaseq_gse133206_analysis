# RNA-seq Public Dataset - Analysis Log

## Dataset

- Accession: GSE133206
- Organism: *Homo sapiens*
- Data type: Paired-end RNA-seq
- Number of samples: 2
- Source: NCBI GEO
- Selected samples:
  - SRR9588748 / GSM3902321: lung cancer
  - SRR9588749 / GSM3902322: normal lung

## Raw Data

- Download tools: `prefetch` + `fastq-dump`
- Format: FASTQ.gz
- Location: `data/raw/`
- Compression: FASTQ files were compressed to significantly reduce disk space usage.
- Paired-end data: two FASTQ files per sample (`_1` and `_2`).

## SRA Metadata

- Source: NCBI SRA
- Retrieved file: `data/metadata/sra/sra_metadata.xml`
- Retrieval method: NCBI Entrez E-utilities (`efetch.fcgi`)
- Library preparation protocol: NEBNext Ultra Directional RNA Library Prep.
- RNA selection/enrichment method: ribosomal RNA depletion using the Epicentre Ribo-Zero kit, according to the protocol described in the SRA metadata.
- Library orientation: stranded protocol.
- Quantification was performed in reverse-stranded mode (`-s 2`).

## Reference Genome and Index

- Genome: *Homo sapiens* (GRCh38)
- Annotation: GENCODE v50, primary assembly
- Annotation file: `gencode.v50.primary_assembly.annotation.gtf`
- Location: `genome/annotation/`
- Index: pre-built STAR index
- Index source: official STAR GitHub repository (GRCh38 version).
- STAR index version: 2.7.4a
- Usage: RNA-seq alignment with STAR.
- Rationale: hardware constraints (16 GB RAM); the index was not generated locally.
- Chromosome naming compatibility: checked between the STAR index, BAM files and GTF annotation.

## Quality Control

### FastQC / MultiQC

- Per base sequence quality: OK
- Per sequence quality scores: OK
- Per base sequence content: bias observed in the first 10 bases (considered compatible with biases commonly observed in RNA-seq data).
- Per sequence GC content: main distribution with a slight secondary GC-rich peak.
- Adapter content: OK
- Decision: no trimming required at this stage.

## Trimming / Cleaning

- Tools considered: Trim Galore! (Q20 quality threshold), Cutadapt.
- Status: not applied (quality considered satisfactory after QC).

## Alignment

- Tool: STAR
- Mode: paired-end RNA-seq alignment.
- FASTQ.gz input handling: on-the-fly decompression (`--readFilesCommand zcat`).
- STAR output: unsorted BAM (`Unsorted`).
- Sorting was subsequently performed with samtools.
- Reference: pre-built GRCh38 STAR index.

### STAR Results

**SRR9588748 - Lung cancer**

- Number of input reads: 80,627,250
- Average read length: 300 bp
- Uniquely mapped reads: 70,561,109 (87.52%)
- Reads mapped to multiple loci: 6,282,486 (7.79%)
- Reads unmapped due to being too short: 3,404,530 (4.22%)
- Mismatch rate per base: 0.14%
- Chimeric reads: 0

**SRR9588749 - Normal lung**

- Number of input reads: 69,155,788
- Average read length: 300 bp
- Uniquely mapped reads: 63,029,942 (91.14%)
- Reads mapped to multiple loci: 2,175,220 (3.15%)
- Reads unmapped due to being too short: 3,833,641 (5.54%)
- Mismatch rate per base: 0.15%
- Chimeric reads: 0

### Interpretation

- Both samples show good unique mapping rates.
- The tumor sample has a lower unique mapping rate than the normal sample.
- The multi-mapping rate is also higher in the tumor sample.
- These differences should be taken into account when interpreting the quantification results.

## BAM Sorting

- Tool: samtools
- Step performed: coordinate sorting of BAM files (`samtools sort`).
- Sorted files:
  - `results/star/SRR9588748Aligned.sortedByCoord.out.bam`
  - `results/star/SRR9588749Aligned.sortedByCoord.out.bam`
- BAM indexing (`samtools index`): not performed at this stage; it can be added if required for visualization or further analyses.

## Quantification

- Tool: featureCounts
- Version: 2.1.1
- Annotation: GENCODE v50 primary assembly.
- Mode: paired-end (`-p --countReadPairs`).
- Strandedness: reverse-stranded (`-s 2`).
- Grouping identifier: `gene_id`.
- Two quantification strategies were performed.

### 1. Exon-Level Quantification

Main parameters:

- `-t exon`: counts fragments associated with exons.
- `-g gene_id`: groups exons by gene identifier.
- Multi-mapping and ambiguous fragments are not counted.

Output file:

`results/featureCounts/gene_counts_exons.txt`

Summary of results:

| Status | Cancer (SRR9588748) | Normal (SRR9588749) |
|---|---:|---:|
| Assigned | 38,289,603 (39.0%) | 40,511,158 (57.9%) |
| Unassigned_MultiMapping | 27,588,198 (28.1%) | 6,993,375 (10.0%) |
| Unassigned_NoFeatures | 28,604,933 (29.2%) | 16,637,330 (23.8%) |
| Unassigned_Ambiguity | 3,666,573 (3.7%) | 5,881,454 (8.4%) |

The other exclusion categories were zero in both samples.

### 2. Full Gene-Body Quantification

Main parameters:

- `-t gene`: counts fragments associated with regions annotated as genes in the GTF file.
- `-g gene_id`: groups regions by gene identifier.
- Intronic regions included within gene annotations can therefore be taken into account.
- Multi-mapping and ambiguous fragments are not counted.

Output file:

`results/featureCounts/gene_counts_full_gene_bodies.txt`

Summary of results:

| Status | Cancer (SRR9588748) | Normal (SRR9588749) |
|---|---:|---:|
| Assigned | 59,030,534 (60.2%) | 48,309,835 (69.0%) |
| Unassigned_MultiMapping | 27,588,198 (28.1%) | 6,993,375 (10.0%) |
| Unassigned_NoFeatures | 3,739,989 (3.8%) | 5,265,305 (7.5%) |
| Unassigned_Ambiguity | 7,790,586 (7.9%) | 9,454,802 (13.5%) |

The other exclusion categories were zero in both samples.

### Comparison and Interpretation

- Full gene-body counting increases the assignment rate compared with exon-level counting.
- This increase is particularly marked in the tumor sample.
- Some fragments not assigned to exons therefore fall within regions covered by gene annotations.
- These fragments may originate from intronic regions, non-coding transcripts or unspliced pre-mRNA.
- However, this comparison alone cannot precisely determine the origin of intragenic fragments.

Both matrices were retained:
- `gene_counts_exons.txt`: matrix intended for conventional gene expression analysis.
- `gene_counts_full_gene_bodies.txt`: complementary matrix for exploring full gene regions.

## Count Matrix Preparation

The matrix intended for expression analysis was constructed from the exon-level quantification results.

- Source file: `results/featureCounts/gene_counts_exons.txt`
- Identifiers: `Geneid` (GENCODE identifiers).
- Retained count columns: Cancer and Normal.
- Genes with a total count of zero across both samples were removed.

Output file:

`results/featureCounts/counts_matrix.tsv`

Results:
- 44,143 genes retained with at least one counted fragment.
- 34,798 genes with zero counts in both samples were excluded.

## Expression Normalization and Exploration

### DESeq2 Normalization

- Environment: R 4.4.3
- Package: DESeq2
- Method: size factors estimated using `estimateSizeFactorsForMatrix()`.
- Matrix used: exon-level gene counts.

Normalization factors obtained:

| Sample | Size factor |
|---|---:|
| Cancer | 1.087968 |
| Normal | 0.919145 |

Sums of normalized counts:

| Sample | Sum of normalized counts |
|---|---:|
| Cancer | 35,193,698 |
| Normal | 44,074,827 |

Normalized counts were calculated by dividing raw counts by the corresponding size factors.

Output files:
- `results/featureCounts/counts_matrix.tsv`
- `results/plots/normalized_expression.tsv`

### Exploratory Visualization

An R script was created:

`workflow/R/expression_visualization.R`

Plots generated in `results/plots/`:

- `expression_scatter.png`: comparison of normalized expression levels between the two samples after log2 transformation.
- `MA_plot.png`: representation of expression differences as a function of mean expression.
- `top_variable_genes.png`: visualization of the 30 genes showing the largest observed expression differences between the two samples.

These plots are exploratory. With only two samples, statistical dispersion and biological variability cannot be reliably estimated.

## Gene Annotation

An annotation table was extracted from the GENCODE v50 file.

- Source: `genome/annotation/gencode.v50.primary_assembly.annotation.gtf`
- Extracted fields:
  - `gene_id`
  - `gene_name`
  - `gene_type`

Output file:

`results/annotation/gene_annotation.tsv`

The annotation information was subsequently merged with the normalized expression matrix.

Output file:

`results/annotation/annotated_expression.tsv`

Main columns:
- `Geneid`
- `Cancer`
- `Normal`
- `Log2_expression_difference`
- `Average_expression`
- `Gene_name`
- `Gene_type`

The expression difference corresponds to the difference between log2-transformed normalized counts with a pseudocount of 1. It is not a log2 fold change estimated through DESeq2 differential expression analysis.

## Exploration of the Most Differentially Expressed Genes

The 30 protein-coding genes showing the largest absolute expression differences were extracted.

- Filter: `Gene_type == "protein_coding"`.
- Ranking: absolute value of `Log2_expression_difference`.
- Output file: `results/annotation/top30_protein_coding.tsv`.

Several genes show substantially higher normalized expression in the tumor sample, including:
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

This list suggests a difference in epithelial expression signatures between the two samples. This observation remains exploratory and does not allow conclusions to be drawn about a tumor-specific signature or histological subtype.

Several genes have zero normalized counts in the normal sample. The observed differences should therefore be interpreted with caution, particularly because of the log2 transformation with a pseudocount.

## Biological Interpretation

An exploratory biological interpretation of the main expression differences observed between the tumor and normal samples was performed based on the 30 protein-coding genes showing the largest absolute expression differences.

This interpretation examines, in particular:
- Markers associated with epithelial differentiation and structure.
- Members of the SERPINB family.
- Other genes associated with epithelial tissues.
- Potential indicators of extracellular matrix remodeling.
- Expression differences in mitochondrial genes.

The observations are discussed in the context of the study and the scientific literature, while taking into account the limitations associated with the small number of samples.

The detailed report, including biological observations, interpretation caveats and bibliographic references, is available here:

[Biological interpretation](results/interpretation/biological_interpretation.md)

## Limitations of the Analysis

- Only one sample is available per condition (cancer and normal).
- The observed differences are descriptive and exploratory.
- The absence of biological replicates prevents reliable estimation of between-sample dispersion and robust statistical differential expression analysis.
- Differences in assignment and multi-mapping rates between the two samples may influence the results.
- Full gene-body quantification does not provide a specific measurement of intronic transcripts.
- The observed expression differences alone cannot establish causal relationships or precisely characterize the tumor subtype.

## Environment

- Environment management: Conda / Mamba
- Environment name: `rnaseq`
- Python: 3.10
- R: 4.4.3
- R package: DESeq2
- Main tools:
  - FastQC
  - MultiQC
  - STAR
  - samtools
  - Subread / featureCounts
  - R
  - DESeq2

## Completed Workflow

1. Data download (SRA -> FASTQ.gz).
2. Retrieval of SRA metadata.
3. Quality control (FastQC - MultiQC).
4. Trimming not applied; quality considered satisfactory after QC.
5. STAR alignment against the indexed human GRCh38 genome.
6. BAM sorting with samtools.
7. Quantification with featureCounts:
   - exon-level counting;
   - complementary full gene-body counting.
8. Count matrix preparation.
9. Exploratory normalization using DESeq2 size factors.
10. Extraction and merging of GENCODE annotations.
11. Exploratory expression visualization.
12. Extraction of the 30 protein-coding genes showing the largest observed expression differences.
13. Exploratory biological interpretation of the main expression differences, supported by scientific literature.

## Future Perspectives

Several complementary analyses could further extend this project:

- Exploration of the most highly expressed genes in each sample.
- Functional analysis of genes showing the largest expression differences (Gene Ontology, pathway enrichment).
- PCA and heatmap generation, for exploratory purposes only, keeping in mind their limited value with only two samples.
- More specific analysis of intronic and exonic regions, if needed.

These perspectives are not part of the analyses currently performed. They may be considered as potential extensions of the project.
