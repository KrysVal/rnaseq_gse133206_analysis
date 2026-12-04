# RNA-seq Analysis – GSE133206

## Overview

This project implements an RNA-seq analysis workflow using publicly available sequencing data from the Gene Expression Omnibus (GEO).

The objective is to process and explore gene expression data from human lung cancer tissue and normal lung tissue, starting from raw sequencing reads and ending with gene-level expression analysis and visualization.

The workflow includes quality control, read alignment, read counting, normalization and exploratory data visualization.

## Dataset

- **GEO accession:** GSE133206
- **Cancer sample:** SRR9588748
- **Normal sample:** SRR9588749
- **Organism:** Homo sapiens
- **Sequencing type:** Paired-end
- **Reference genome:** GRCh38
- **Gene annotation:** GENCODE v50
- **Library preparation:** rRNA depletion

The dataset contains one cancer sample and one normal lung sample. The analysis is therefore exploratory and is not designed to provide statistically robust differential expression results.

## Workflow

The analysis is organized into the following steps:

1. **Data acquisition**
   - Download sequencing data using SRA Toolkit.
   - Convert SRA files into FASTQ format.

2. **Quality control**
   - Run FastQC on raw sequencing reads.
   - Aggregate quality reports using MultiQC.

3. **Read alignment**
   - Align reads to the GRCh38 reference genome using STAR.
   - Sort alignment files using SAMtools.

4. **Read counting**
   - Quantify gene expression using featureCounts.
   - Perform exon-level counting as the primary approach.
   - Generate additional gene-body counts for exploratory comparison.

5. **Expression analysis**
   - Build a gene count matrix.
   - Normalize counts using DESeq2 size-factor estimation.
   - Annotate genes using GENCODE v50.
   - Generate exploratory expression visualizations using ggplot2.

## Key results

The completed analysis produced the following results:

- **44,143 genes** in the final annotated expression table.
- **17,682 protein-coding genes** identified in the annotation.
- Size factors estimated using DESeq2:
  - Cancer: **1.087968**
  - Normal: **0.919145**
- A normalized gene expression matrix.
- An annotated expression table.
- A list of the 30 protein-coding genes showing the largest expression differences between the two samples.

These results describe the output of the exploratory workflow. They should not be interpreted as statistically significant differential expression, given the presence of only one sample per condition.

## Visual results

### Expression comparison

![Expression scatter plot](results/plots/expression_scatter.png)

### MA-style plot

![MA plot](results/plots/MA_plot.png)

### Top 30 genes with the largest expression differences

![Top variable genes](results/plots/top_variable_genes.png)

## Quality control

MultiQC is used to aggregate FastQC reports and provide an overview of sequencing read quality.

The generated report is available here:

[View the MultiQC report](results/multiqc/multiqc_report.html)

## Main output files

| File | Description |
|---|---|
| `results/plots/normalized_expression.tsv` | Normalized gene expression matrix |
| `results/annotation/annotated_expression.tsv` | Annotated expression table |
| `results/annotation/top30_protein_coding.tsv` | Top 30 protein-coding genes |
| `results/multiqc/multiqc_report.html` | Aggregated quality control report |

## Tools and technologies

- Bash
- SRA Toolkit
- FastQC
- MultiQC
- STAR
- SAMtools
- Subread / featureCounts
- R
- DESeq2
- ggplot2
- GENCODE

## Project structure

```text
rnaseq-public/
├── workflow/
│   ├── rnaseq_pipeline.sh
│   └── R/
│       └── expression_visualization.R
├── results/
│   ├── multiqc/
│   ├── plots/
│   └── annotation/
├── analysis_log.md
├── .gitignore
└── README.md
```

## Running the pipeline

The main workflow can be launched with:

```bash
bash workflow/rnaseq_pipeline.sh
```

The project directory is currently configured in the pipeline script and may need to be adapted to the local environment.

Raw sequencing data, reference genome files, alignment files and intermediate files are excluded from the Git repository to keep it lightweight.

### Biological interpretation

A biological interpretation of the main expression patterns is available here:

- [Biological interpretation](results/interpretation/biological_interpretation.md)

## Limitations

This project uses one sample per condition. Consequently:

- No biological variability can be estimated.
- No robust statistical differential expression analysis can be performed.
- Observed expression differences are exploratory and should not be interpreted as statistically significant findings.

## Author

Personal bioinformatics project focused on RNA-seq data processing, gene expression analysis and reproducible computational workflows.
