#!/bin/bash

set -Eeuo pipefail

# ============================================================
# RNA-seq pipeline - GSE133206
# ============================================================

# ------------------------------------------------------------
# 1. Configuration
# ------------------------------------------------------------

PROJECT_DIR="/media/krys/VERBATIM/rnaseq-public"

STAR_INDEX="$PROJECT_DIR/genome/star_index/star_genome"
GENOME_URL="https://github.com/alexdobin/STAR/releases/download/2.7.10a/STAR_genome_GRCh38.tar.gz"

GTF_FILE="$PROJECT_DIR/genome/annotation/gencode.v50.primary_assembly.annotation.gtf"
GTF_URL="https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_50/gencode.v50.primary_assembly.annotation.gtf.gz"

SRA_METADATA="$PROJECT_DIR/data/metadata/sra/sra_metadata.xml"

SAMPLES_FILE="$PROJECT_DIR/samples.txt"

THREADS=4

# Échantillons attendus, dans l'ordre Cancer puis Normal
CANCER_SRR="SRR9588748"
NORMAL_SRR="SRR9588749"

# ------------------------------------------------------------
# 2. Initialisation
# ------------------------------------------------------------

cd "$PROJECT_DIR"

echo "=========================================="
echo "Starting RNA-seq pipeline"
echo "Project: $PROJECT_DIR"
echo "=========================================="

# Vérification des outils
REQUIRED_TOOLS=(
    prefetch
    fastq-dump
    fastqc
    multiqc
    STAR
    samtools
    featureCounts
    python
    Rscript
    wget
    gzip
    awk
    tar
)

for TOOL in "${REQUIRED_TOOLS[@]}"; do
    if ! command -v "$TOOL" >/dev/null 2>&1; then
        echo "ERROR: $TOOL is not installed."
        exit 1
    fi
done

# Vérification des échantillons
if [[ ! -f "$SAMPLES_FILE" ]]; then
    echo "ERROR: samples.txt not found."
    exit 1
fi

mapfile -t SAMPLES < <(grep -v '^[[:space:]]*$' "$SAMPLES_FILE")

if [[ "${SAMPLES[0]:-}" != "$CANCER_SRR" ||
      "${SAMPLES[1]:-}" != "$NORMAL_SRR" ||
      "${#SAMPLES[@]}" -ne 2 ]]; then
    echo "ERROR: Unexpected sample order in samples.txt."
    echo "Expected: $CANCER_SRR followed by $NORMAL_SRR"
    exit 1
fi

# ------------------------------------------------------------
# 3. Création de l'arborescence
# ------------------------------------------------------------

mkdir -p \
    genome/star_index \
    genome/annotation \
    data/raw/tmp \
    data/fastqc \
    data/metadata/sra \
    results/multiqc \
    results/star \
    results/featureCounts \
    results/plots \
    results/annotation \
    tmp_samtools \
    workflow/R

# ------------------------------------------------------------
# 4. Téléchargement de l'index STAR
# ------------------------------------------------------------

if [[ ! -f "$STAR_INDEX/Genome" ]]; then

    echo "Downloading STAR genome index..."

    wget -O genome/star_index.tar.gz "$GENOME_URL"

    mkdir -p "$STAR_INDEX"

    tar -xzf genome/star_index.tar.gz \
        -C "$STAR_INDEX" \
        --strip-components=1

    rm genome/star_index.tar.gz

else
    echo "STAR index already exists. Skipping."
fi

# ------------------------------------------------------------
# 5. Téléchargement de l'annotation GENCODE
# ------------------------------------------------------------

if [[ ! -f "$GTF_FILE" ]]; then

    echo "Downloading GENCODE v50 annotation..."

    wget -O "${GTF_FILE}.gz" "$GTF_URL"

    gzip -t "${GTF_FILE}.gz"
    gunzip "${GTF_FILE}.gz"

else
    echo "GENCODE annotation already exists. Skipping."
fi

# ------------------------------------------------------------
# 6. Métadonnées SRA
# ------------------------------------------------------------

if [[ ! -s "$SRA_METADATA" ]]; then

    echo "Downloading SRA metadata..."

    python - <<'PY' > "$SRA_METADATA"
import urllib.request
import urllib.parse

params = urllib.parse.urlencode({
    "db": "sra",
    "id": "SRR9588748,SRR9588749",
    "rettype": "full",
    "retmode": "xml"
})

url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?" + params

with urllib.request.urlopen(url) as response:
    print(response.read().decode("utf-8"))
PY

else
    echo "SRA metadata already exists. Skipping."
fi

# ------------------------------------------------------------
# 7. Téléchargement et traitement des échantillons
# ------------------------------------------------------------

for SRR in "${SAMPLES[@]}"; do

    echo
    echo "=========================================="
    echo "Processing $SRR"
    echo "=========================================="

    BAM_SORTED="results/star/${SRR}Aligned.sortedByCoord.out.bam"

    FASTQ1="data/raw/${SRR}_1.fastq.gz"
    FASTQ2="data/raw/${SRR}_2.fastq.gz"

    # --------------------------------------------------------
    # Téléchargement et conversion SRA
    # --------------------------------------------------------

    if [[ ! -s "$FASTQ1" || ! -s "$FASTQ2" ]]; then

        echo "Downloading $SRR..."

        prefetch "$SRR" -O data/raw/tmp/

        SRA_FILE="data/raw/tmp/$SRR/$SRR.sra"

        if [[ ! -s "$SRA_FILE" ]]; then
            echo "ERROR: SRA file not found: $SRA_FILE"
            exit 1
        fi

        echo "Converting SRA to FASTQ.gz..."

        fastq-dump \
            --split-files \
            --gzip \
            "$SRA_FILE" \
            -O data/raw/

        rm -rf "data/raw/tmp/$SRR"

    else
        echo "FASTQ files already exist. Skipping download."
    fi

    # Vérification FASTQ
    if [[ ! -s "$FASTQ1" || ! -s "$FASTQ2" ]]; then
        echo "ERROR: FASTQ files missing for $SRR."
        exit 1
    fi

    # --------------------------------------------------------
    # FastQC
    # --------------------------------------------------------

    if [[ ! -s "data/fastqc/${SRR}_1_fastqc.html" ||
          ! -s "data/fastqc/${SRR}_2_fastqc.html" ]]; then

        echo "Running FastQC..."

        fastqc \
            "$FASTQ1" \
            "$FASTQ2" \
            -o data/fastqc \
            -t "$THREADS"

    else
        echo "FastQC reports already exist. Skipping."
    fi

    # --------------------------------------------------------
    # STAR alignment and BAM sorting
    # --------------------------------------------------------

    if [[ ! -s "$BAM_SORTED" ]]; then

        echo "Running STAR alignment..."

        STAR \
            --runThreadN "$THREADS" \
            --genomeDir "$STAR_INDEX" \
            --readFilesIn "$FASTQ1" "$FASTQ2" \
            --readFilesCommand zcat \
            --outFileNamePrefix "results/star/${SRR}_" \
            --outSAMtype BAM Unsorted

        UNSORTED_BAM="results/star/${SRR}_Aligned.out.bam"

        if [[ ! -s "$UNSORTED_BAM" ]]; then
            echo "ERROR: STAR output BAM not found."
            exit 1
        fi

        echo "Sorting BAM..."

        mkdir -p "tmp_samtools/$SRR"

        samtools sort \
            -@ "$THREADS" \
            -m 1G \
            -T "tmp_samtools/$SRR" \
            -o "$BAM_SORTED" \
            "$UNSORTED_BAM"

        rm "$UNSORTED_BAM"

    else
        echo "Sorted BAM already exists. Skipping alignment."
    fi

    # Vérification BAM
    if [[ ! -s "$BAM_SORTED" ]]; then
        echo "ERROR: Sorted BAM missing for $SRR."
        exit 1
    fi

    echo "[Done] $SRR"

done

# ------------------------------------------------------------
# 8. MultiQC
# ------------------------------------------------------------

echo "Generating MultiQC report..."

multiqc \
    data/fastqc \
    -o results/multiqc \
    --force

# ------------------------------------------------------------
# 9. featureCounts - exon-level quantification
# ------------------------------------------------------------

EXON_COUNTS="results/featureCounts/gene_counts_exons.txt"

if [[ ! -s "$EXON_COUNTS" ]]; then

    echo "Running featureCounts on exons..."

    featureCounts \
        -T "$THREADS" \
        -p \
        --countReadPairs \
        -s 2 \
        -t exon \
        -g gene_id \
        -a "$GTF_FILE" \
        -o "$EXON_COUNTS" \
        "results/star/${CANCER_SRR}Aligned.sortedByCoord.out.bam" \
        "results/star/${NORMAL_SRR}Aligned.sortedByCoord.out.bam"

else
    echo "Exon counts already exist. Skipping."
fi

# ------------------------------------------------------------
# 10. featureCounts - gene-body quantification
# ------------------------------------------------------------

GENE_COUNTS="results/featureCounts/gene_counts_full_gene_bodies.txt"

if [[ ! -s "$GENE_COUNTS" ]]; then

    echo "Running featureCounts on gene bodies..."

    featureCounts \
        -T "$THREADS" \
        -p \
        --countReadPairs \
        -s 2 \
        -t gene \
        -g gene_id \
        -a "$GTF_FILE" \
        -o "$GENE_COUNTS" \
        "results/star/${CANCER_SRR}Aligned.sortedByCoord.out.bam" \
        "results/star/${NORMAL_SRR}Aligned.sortedByCoord.out.bam"

else
    echo "Gene-body counts already exist. Skipping."
fi

# ------------------------------------------------------------
# 11. Génération de la matrice de comptage
# ------------------------------------------------------------

COUNTS_MATRIX="results/featureCounts/counts_matrix.tsv"

if [[ ! -s "$COUNTS_MATRIX" ]]; then

    echo "Generating counts matrix..."

    Rscript -e '
    counts <- read.delim(
        "results/featureCounts/gene_counts_exons.txt",
        comment.char = "#",
        check.names = FALSE
    )

    if (ncol(counts) < 8) {
        stop("Unexpected featureCounts output format.")
    }

    matrix <- counts[, c(1, 7, 8)]
    colnames(matrix) <- c("Geneid", "Cancer", "Normal")

    write.table(
        matrix,
        "results/featureCounts/counts_matrix.tsv",
        sep = "\t",
        quote = FALSE,
        row.names = FALSE
    )
    '

else
    echo "Counts matrix already exists. Skipping."
fi

# ------------------------------------------------------------
# 12. Extraction des annotations GENCODE
# ------------------------------------------------------------

GENE_ANNOTATION="results/annotation/gene_annotation.tsv"

if [[ ! -s "$GENE_ANNOTATION" ]]; then

    echo "Extracting gene annotations from GENCODE..."

    awk -F '\t' '
    BEGIN {
        OFS = "\t"
        print "Geneid", "Gene_name", "Gene_type"
    }

    $3 == "gene" {

        gene_id = ""
        gene_name = ""
        gene_type = ""

        n = split($9, a, ";")

        for (i = 1; i <= n; i++) {

            gsub(/^ +| +$/, "", a[i])

            if (a[i] ~ /^gene_id /) {
                sub(/^gene_id "/, "", a[i])
                sub(/"$/, "", a[i])
                gene_id = a[i]
            }

            else if (a[i] ~ /^gene_name /) {
                sub(/^gene_name "/, "", a[i])
                sub(/"$/, "", a[i])
                gene_name = a[i]
            }

            else if (a[i] ~ /^gene_type /) {
                sub(/^gene_type "/, "", a[i])
                sub(/"$/, "", a[i])
                gene_type = a[i]
            }
        }

        if (gene_id != "") {
            print gene_id, gene_name, gene_type
        }
    }
    ' "$GTF_FILE" > "$GENE_ANNOTATION"

else
    echo "Gene annotation already exists. Skipping."
fi

# ------------------------------------------------------------
# 13. Vérification des fichiers nécessaires à R
# ------------------------------------------------------------

for FILE in "$COUNTS_MATRIX" "$GENE_ANNOTATION"; do

    if [[ ! -s "$FILE" ]]; then
        echo "ERROR: Required file missing or empty: $FILE"
        exit 1
    fi

done

echo "Input files for R analysis verified."

# ------------------------------------------------------------
# 14. Analyse R
# ------------------------------------------------------------

echo "Running R analysis..."

Rscript workflow/R/expression_visualization.R

# ------------------------------------------------------------
# 15. Fin du pipeline
# ------------------------------------------------------------

echo
echo "=========================================="
echo "RNA-seq pipeline completed successfully!"
echo "=========================================="
