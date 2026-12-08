# ==========================================
# RNA-seq workflow - GSE133206
# ==========================================

configfile: "config/config.yaml"

SAMPLES = list(config["samples"].keys())
SRR = config["samples"]

THREADS = config["threads"]
STAR_INDEX = config["genome"]["star_index"]
GTF = config["annotation"]["gtf"]


# ==========================================
# Final targets
# ==========================================

rule all:
    input:
        expand(
            "data/fastqc/{srr}_1_fastqc.html",
            srr=SRR.values()
        ),
        expand(
            "data/fastqc/{srr}_2_fastqc.html",
            srr=SRR.values()
        ),
        "results/multiqc/multiqc_report.html",
        expand(
            "results/star/{srr}Aligned.sortedByCoord.out.bam",
            srr=SRR.values()
        ),
        "results/featureCounts/gene_counts_exons.txt",
        "results/featureCounts/gene_counts_full_gene_bodies.txt",
        "results/featureCounts/counts_matrix.tsv",
        "results/annotation/gene_annotation.tsv",
        "results/plots/normalized_expression.tsv",
        "results/plots/expression_scatter.png",
        "results/plots/MA_plot.png",
        "results/annotation/annotated_expression.tsv",
        "results/annotation/top30_protein_coding.tsv",
        "results/plots/top_variable_genes.png",
        config["sra"]["metadata"]


# ==========================================
# Reference files
# ==========================================

rule download_star_index:
    output:
        genome="genome/star_index/star_genome/Genome"
    params:
        url=config["genome"]["star_index_url"]
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p genome/star_index

        wget -O genome/star_index/star_index.tar.gz "{params.url}"

        tar -xzf genome/star_index/star_index.tar.gz \
            -C genome/star_index

        rm genome/star_index/star_index.tar.gz
        """


rule download_gtf:
    output:
        GTF
    params:
        url=config["annotation"]["gtf_url"]
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p genome/annotation

        wget -O {output}.gz "{params.url}"

        gunzip -f {output}.gz
        """


# ==========================================
# SRA metadata
# ==========================================

rule download_sra_metadata:
    output:
        config["sra"]["metadata"]
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p data/metadata/sra

        wget -O {output} \
        "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=sra&id=SRR9588748,SRR9588749&rettype=full&retmode=xml"
        """


# ==========================================
# SRA download and FASTQ conversion
# ==========================================

rule fastq:
    output:
        read1="data/raw/{srr}_1.fastq.gz",
        read2="data/raw/{srr}_2.fastq.gz"
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p data/raw/tmp

        prefetch {wildcards.srr} -O data/raw/tmp/

        fastq-dump \
            --split-files \
            --gzip \
            data/raw/tmp/{wildcards.srr}/{wildcards.srr}.sra \
            -O data/raw/
        """


# ==========================================
# Quality control
# ==========================================

rule fastqc:
    input:
        read1="data/raw/{srr}_1.fastq.gz",
        read2="data/raw/{srr}_2.fastq.gz"
    output:
        html1="data/fastqc/{srr}_1_fastqc.html",
        html2="data/fastqc/{srr}_2_fastqc.html"
    threads:
        THREADS
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p data/fastqc

        fastqc \
            --threads {threads} \
            --outdir data/fastqc \
            {input.read1} {input.read2}
        """


rule multiqc:
    input:
        expand(
            "data/fastqc/{srr}_1_fastqc.html",
            srr=SRR.values()
        ),
        expand(
            "data/fastqc/{srr}_2_fastqc.html",
            srr=SRR.values()
        )
    output:
        "results/multiqc/multiqc_report.html"
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p results/multiqc

        multiqc \
            data/fastqc/ \
            --outdir results/multiqc/ \
            --filename multiqc_report.html \
            --force
        """


# ==========================================
# STAR alignment
# ==========================================

rule star_alignment:
    input:
        read1="data/raw/{srr}_1.fastq.gz",
        read2="data/raw/{srr}_2.fastq.gz",
        genome=f"{STAR_INDEX}/Genome"
    output:
        bam="results/star/{srr}Aligned.sortedByCoord.out.bam"
    threads:
        THREADS
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p results/star

        STAR \
            --runThreadN {threads} \
            --genomeDir {STAR_INDEX} \
            --readFilesIn {input.read1} {input.read2} \
            --readFilesCommand zcat \
            --outFileNamePrefix results/star/{wildcards.srr} \
            --outSAMtype BAM SortedByCoordinate
        """


# ==========================================
# Read counting
# ==========================================

rule featurecounts_exons:
    input:
        bams=expand(
            "results/star/{srr}Aligned.sortedByCoord.out.bam",
            srr=SRR.values()
        ),
        gtf=GTF
    output:
        "results/featureCounts/gene_counts_exons.txt"
    threads:
        THREADS
    params:
        strand=config["featurecounts"]["strand"],
        feature=config["featurecounts"]["feature_exons"],
        attribute=config["featurecounts"]["attribute"]
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p results/featureCounts

        featureCounts \
            -T {threads} \
            -p --countReadPairs \
            -s {params.strand} \
            -t {params.feature} \
            -g {params.attribute} \
            -a {input.gtf} \
            -o {output} \
            {input.bams}
        """


rule featurecounts_genes:
    input:
        bams=expand(
            "results/star/{srr}Aligned.sortedByCoord.out.bam",
            srr=SRR.values()
        ),
        gtf=GTF
    output:
        "results/featureCounts/gene_counts_full_gene_bodies.txt"
    threads:
        THREADS
    params:
        strand=config["featurecounts"]["strand"],
        feature=config["featurecounts"]["feature_genes"],
        attribute=config["featurecounts"]["attribute"]
    conda:
        "envs/bioinformatics.yaml"
    shell:
        """
        mkdir -p results/featureCounts

        featureCounts \
            -T {threads} \
            -p --countReadPairs \
            -s {params.strand} \
            -t {params.feature} \
            -g {params.attribute} \
            -a {input.gtf} \
            -o {output} \
            {input.bams}
        """


# ==========================================
# Count matrix
# ==========================================

rule counts_matrix:
    input:
        "results/featureCounts/gene_counts_exons.txt"
    output:
        "results/featureCounts/counts_matrix.tsv"
    conda:
        "envs/r_analysis.yaml"
    shell:
        """
        Rscript -e '
        counts <- read.delim("{input}", comment.char="#", check.names=FALSE)
        matrix <- counts[, c(1, 7, 8)]
        colnames(matrix) <- c("Geneid", "Cancer", "Normal")
        write.table(matrix, "{output}", sep="\\t",
                    quote=FALSE, row.names=FALSE)
        '
        """


# ==========================================
# Gene annotation
# ==========================================

rule gene_annotation:
    input:
        GTF
    output:
        "results/annotation/gene_annotation.tsv"
    conda:
        "envs/bioinformatics.yaml"
    shell:
        r"""
        mkdir -p results/annotation

        gawk -F '\t' '
        $3 == "gene" {{
            match($9, /gene_id "([^"]+)"/, id)
            match($9, /gene_name "([^"]+)"/, name)
            match($9, /gene_type "([^"]+)"/, type)
            if (id[1] != "") {{
                print id[1] "\t" name[1] "\t" type[1]
            }}
        }}' {input} > {output}.tmp

        printf "Geneid\tGene_name\tGene_type\n" > {output}
        cat {output}.tmp >> {output}
        rm {output}.tmp
        """


# ==========================================
# Expression analysis
# ==========================================

rule expression_analysis:
    input:
        counts="results/featureCounts/counts_matrix.tsv",
        annotation="results/annotation/gene_annotation.tsv",
        script="workflow/R/expression_visualization.R"
    output:
        expression="results/plots/normalized_expression.tsv",
        scatter="results/plots/expression_scatter.png",
        ma="results/plots/MA_plot.png",
        annotated="results/annotation/annotated_expression.tsv",
        top30="results/annotation/top30_protein_coding.tsv",
        top_plot="results/plots/top_variable_genes.png"
    conda:
        "envs/r_analysis.yaml"
    shell:
        """
        Rscript {input.script}
        """
