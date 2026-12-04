library(DESeq2)
library(ggplot2)

# --------------------------------------------------
# 1. Configuration
# --------------------------------------------------

input_file <- "results/featureCounts/counts_matrix.tsv"
annotation_file <- "results/annotation/gene_annotation.tsv"

output_dir <- "results/plots"
annotation_dir <- "results/annotation"

dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(annotation_dir, showWarnings = FALSE, recursive = TRUE)


# --------------------------------------------------
# 2. Importation des comptages
# --------------------------------------------------

if (!file.exists(input_file)) {
    stop("Fichier de comptage introuvable : ", input_file)
}

counts <- read.delim(
    input_file,
    row.names = 1,
    check.names = FALSE
)

counts <- as.matrix(counts)
storage.mode(counts) <- "integer"

if (!all(c("Cancer", "Normal") %in% colnames(counts))) {
    stop("Les colonnes Cancer et Normal sont absentes de la matrice.")
}

cat("Nombre de gènes :", nrow(counts), "\n")


# --------------------------------------------------
# 3. Normalisation DESeq2
# --------------------------------------------------

size_factors <- estimateSizeFactorsForMatrix(counts)

normalized_counts <- sweep(counts, 2, size_factors, "/")
log_counts <- log2(normalized_counts + 1)

cat("Facteurs de normalisation :\n")
print(size_factors)


# --------------------------------------------------
# 4. Préparation des données d'expression
# --------------------------------------------------

ma_data <- data.frame(
    Geneid = rownames(log_counts),
    A = (log_counts[, "Cancer"] + log_counts[, "Normal"]) / 2,
    M = log_counts[, "Cancer"] - log_counts[, "Normal"]
)

expression <- data.frame(
    Geneid = rownames(log_counts),
    Cancer = log_counts[, "Cancer"],
    Normal = log_counts[, "Normal"],
    Log2_expression_difference = ma_data$M,
    Average_expression = ma_data$A
)

write.table(
    expression,
    file = file.path(output_dir, "normalized_expression.tsv"),
    sep = "\t",
    quote = FALSE,
    row.names = FALSE
)


# --------------------------------------------------
# 5. Scatter plot
# --------------------------------------------------

scatter_data <- data.frame(
    Cancer = log_counts[, "Cancer"],
    Normal = log_counts[, "Normal"]
)

p_scatter <- ggplot(
    scatter_data,
    aes(x = Normal, y = Cancer)
) +
    geom_point(alpha = 0.25, size = 0.7) +
    geom_abline(
        slope = 1,
        intercept = 0,
        linetype = "dashed"
    ) +
    labs(
        title = "Gene expression: Cancer vs Normal",
        subtitle = "Log2 normalized counts",
        x = "Normal (log2 normalized counts)",
        y = "Cancer (log2 normalized counts)"
    ) +
    theme_minimal()

ggsave(
    file.path(output_dir, "expression_scatter.png"),
    p_scatter,
    width = 8,
    height = 6,
    dpi = 300
)


# --------------------------------------------------
# 6. MA plot
# --------------------------------------------------

p_ma <- ggplot(ma_data, aes(x = A, y = M)) +
    geom_point(alpha = 0.25, size = 0.7) +
    geom_hline(
        yintercept = 0,
        linetype = "dashed"
    ) +
    labs(
        title = "MA plot: Cancer vs Normal",
        subtitle = "Exploratory comparison using log2 normalized counts + 1",
        x = "Average log2 normalized expression (A)",
        y = "Log2 expression difference (M)"
    ) +
    theme_minimal()

ggsave(
    file.path(output_dir, "MA_plot.png"),
    p_ma,
    width = 8,
    height = 6,
    dpi = 300
)


# --------------------------------------------------
# 7. Importation des annotations GENCODE
# --------------------------------------------------

if (!file.exists(annotation_file)) {
    stop("Fichier d'annotation introuvable : ", annotation_file)
}

annotation <- read.delim(
    annotation_file,
    stringsAsFactors = FALSE,
    check.names = FALSE
)

required_columns <- c("Geneid", "Gene_name", "Gene_type")

if (!all(required_columns %in% colnames(annotation))) {
    stop("Colonnes manquantes dans le fichier d'annotation.")
}

if (nrow(annotation) == 0) {
    stop("Le fichier d'annotation est vide.")
}

cat("Annotations chargées :", nrow(annotation), "\n")


# --------------------------------------------------
# 8. Fusion expression et annotations
# --------------------------------------------------

annotated_expression <- merge(
    expression,
    annotation,
    by = "Geneid",
    all.x = TRUE
)

cat("Lignes après fusion :", nrow(annotated_expression), "\n")

protein_coding <- annotated_expression[
    !is.na(annotated_expression$Gene_type) &
    trimws(annotated_expression$Gene_type) == "protein_coding",
]

cat("Gènes protein_coding :", nrow(protein_coding), "\n")

if (nrow(protein_coding) == 0) {
    stop("Aucun gène protein_coding trouvé. Vérifier les annotations.")
}


write.table(
    annotated_expression,
    file = file.path(annotation_dir, "annotated_expression.tsv"),
    sep = "\t",
    quote = FALSE,
    row.names = FALSE
)


# --------------------------------------------------
# 9. Sélection des 30 plus grandes différences
# --------------------------------------------------

protein_coding <- protein_coding[
    !is.na(protein_coding$Log2_expression_difference),
]

protein_coding <- protein_coding[
    order(
        abs(protein_coding$Log2_expression_difference),
        decreasing = TRUE
    ),
]

if (nrow(protein_coding) < 30) {
    stop("Moins de 30 gènes protein_coding disponibles.")
}

top30 <- head(protein_coding, 30)

top30$Gene_label <- ifelse(
    is.na(top30$Gene_name) | top30$Gene_name == "",
    top30$Geneid,
    top30$Gene_name
)

write.table(
    top30,
    file = file.path(annotation_dir, "top30_protein_coding.tsv"),
    sep = "\t",
    quote = FALSE,
    row.names = FALSE
)

cat("Top 30 créé :", nrow(top30), "gènes\n")


# --------------------------------------------------
# 10. Graphique des 30 gènes
# --------------------------------------------------

top30_long <- rbind(
    data.frame(
        Gene_label = top30$Gene_label,
        Sample = rep("Cancer", nrow(top30)),
        Expression = top30$Cancer
    ),
    data.frame(
        Gene_label = top30$Gene_label,
        Sample = rep("Normal", nrow(top30)),
        Expression = top30$Normal
    )
)

top30_long$Gene_label <- factor(
    top30_long$Gene_label,
    levels = rev(top30$Gene_label)
)

p_top <- ggplot(
    top30_long,
    aes(x = Gene_label, y = Expression, fill = Sample)
) +
    geom_col(position = "dodge") +
    coord_flip() +
    labs(
        title = "Top 30 genes with largest expression differences",
        subtitle = "Protein-coding genes",
        x = "Gene",
        y = "Log2 normalized counts"
    ) +
    theme_minimal()

ggsave(
    file.path(output_dir, "top_variable_genes.png"),
    p_top,
    width = 10,
    height = 9,
    dpi = 300
)


# --------------------------------------------------
# 11. Résumé
# --------------------------------------------------

cat("\nAnalyse terminée.\n")
cat("Graphiques enregistrés dans :", output_dir, "\n")
cat("Annotations enregistrées dans :", annotation_dir, "\n")
