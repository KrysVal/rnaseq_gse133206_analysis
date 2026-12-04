# Biological Interpretation of RNA-seq Results

## 1. Overview of the results

The exploratory comparison of gene expression profiles between the lung cancer sample and the normal lung sample identified several genes with higher normalized expression in the tumor sample.

Among the 30 genes showing the largest expression differences, notable examples include **CLCA4, SERPINB3, DSG3, CLCA2, KRT14, SERPINB4, SERPINB5, MMP13, LY6D, and KRT6B**.

Several of these genes are associated with epithelial cell differentiation, cell adhesion, tissue organization, and extracellular matrix remodeling.

The results therefore suggest differences in epithelial-associated gene expression between the two tissue samples. These observations are descriptive and apply only to the samples analyzed.

## 2. Main biological features

### 2.1. Epithelial differentiation and structural organization

Several genes showing higher expression in the tumor sample are involved in epithelial cell structure and differentiation.

- **KRT14 and KRT6B** encode keratins, which are intermediate filament proteins contributing to the structural integrity of epithelial cells.
- **DSG3** encodes desmoglein 3, a component of desmosomes involved in cell-to-cell adhesion.
- **CLCA2 and CLCA4** belong to a family of proteins associated with epithelial tissues and epithelial differentiation.

These genes suggest differences in epithelial-associated expression between the tumor and normal samples.

Importantly, previous studies have identified DSG3, KRT6B, and CLCA2 among genes that help distinguish lung adenocarcinoma from lung squamous cell carcinoma [2,3]. This provides relevant biological context for our observations, although it does not establish the histological identity or differentiation state of the tumor analyzed here.

### 2.2. SERPINB family

Several members of the SERPINB family were among the genes showing the largest expression differences:

- **SERPINB3**
- **SERPINB4**
- **SERPINB5**
- **SERPINB11**
- **SERPINB13**

These genes encode proteins belonging to the serpin family, which includes protease inhibitors involved in different cellular processes.

SERPINB3 has been investigated in non-small-cell lung cancer in relation to chemotherapy response and prognosis. Petty et al. reported associations between SERPINB3 expression and clinical outcomes in different NSCLC histological groups [4].

The presence of several SERPINB family members among the genes with higher expression in our tumor sample is therefore noteworthy. However, the biological roles and clinical implications of individual SERPINB genes should not be assumed to be identical.

### 2.3. Additional epithelial-associated genes

Other genes in the top 30 list provide further evidence of differences in epithelial-associated expression:

- **LY6D** is associated with epithelial differentiation and is expressed in several epithelial tissues.
- **GJB6** encodes connexin 30, a protein involved in gap junctions and intercellular communication.
- **CEACAM5** encodes a cell-surface glycoprotein involved in cell adhesion and intercellular interactions.
- **BPIFA1 and BPIFB1** encode proteins associated with the respiratory tract and airway defense mechanisms.
- **ADH7** encodes an alcohol dehydrogenase expressed in several epithelial tissues.

Together, these genes illustrate the diversity of biological functions represented in the tumor-associated expression profile.

### 2.4. Extracellular matrix remodeling

**MMP13** was also among the genes showing higher expression in the tumor sample.

MMP13 encodes matrix metalloproteinase 13, an enzyme involved in extracellular matrix degradation and remodeling.

Matrix metalloproteinases can contribute to changes in tissue architecture and the tumor microenvironment. However, the expression of MMP13 alone is not sufficient to establish increased invasive or metastatic activity in this sample.

### 2.5. Mitochondrial gene expression

Three mitochondrial genes were also present among the genes showing the largest expression differences:

- **MT-CYB**
- **MT-ND5**
- **MT-ND6**

These genes encode subunits of mitochondrial respiratory chain complexes.

Their higher expression in the tumor sample may reflect differences in mitochondrial activity, cellular composition, or mitochondrial RNA abundance between the two tissue samples.

Further investigation of mitochondrial gene expression and metabolic pathways would be required to determine the biological significance of this observation.

## 3. Squamous-associated markers in the context of lung adenocarcinoma

The expression profile contains several genes that have previously been investigated as markers distinguishing lung adenocarcinoma (LUAD) from lung squamous cell carcinoma (LUSC).

In particular, **DSG3, KRT6B, CLCA2, KRT14, and SERPINB13** have been reported in studies comparing these two histological subtypes [2,3].

Xiao et al. identified DSG3, KRT6B, CLCA2, and SERPINB13 among genes showing differences between lung adenocarcinoma and squamous cell carcinoma across several public datasets [2]. Dong et al. also investigated DSG3 and KRT14 as potential markers for distinguishing LUAD from LUSC [3].

This is an interesting observation because the publication associated with our dataset describes a patient with stage IIB lung adenocarcinoma [1].

However, an important distinction must be made: these publications compare different tumor histologies, whereas our analysis compares one tumor sample with one normal lung sample.

Consequently, the higher expression of these genes in our tumor sample does not demonstrate that the tumor has undergone squamous differentiation or that its histological classification is incorrect.

Possible explanations include molecular heterogeneity within the tumor, differences in cellular composition between the tissue samples, or the presence of epithelial expression features that are not exclusive to a particular histological subtype.

These possibilities cannot be distinguished using the current dataset alone.

Furthermore, the correspondence between the patient described in the publication and the specific GEO sample (GSM3902321) should be considered probable but not formally confirmed by the available sample metadata.

## 4. Limitations

Several limitations must be considered when interpreting these results.

### 4.1. Limited sample size

The analysis includes only one tumor sample and one normal lung sample.

Consequently, the observed differences describe these two specific samples and cannot be generalized to lung cancer patients as a whole.

### 4.2. No statistical differential expression analysis

The expression values were normalized using size factors and transformed using log2(normalized expression + 1).

The reported expression differences correspond to simple differences between these transformed values. They are not statistical log2 fold changes obtained from a differential expression model.

No statistical testing was performed. Therefore, the observed differences cannot be described as statistically significant.

### 4.3. Bulk tissue composition

The analysis was performed on bulk RNA extracted from tissue samples.

The resulting expression profiles may reflect contributions from tumor cells, normal epithelial cells, stromal cells, immune cells, and other components of the tumor microenvironment.

Some expression differences may therefore result from differences in cellular composition rather than changes in gene expression within tumor cells themselves.

### 4.4. Interpretation of individual genes

The presence of a gene among the top 30 expression differences does not establish that it plays a causal role in tumor development.

Functional interpretation should be considered in the context of additional biological evidence and pathway-level analyses.

## 5. Conclusion

The exploratory analysis identified a set of genes with higher normalized expression in the lung cancer sample compared with the normal lung sample.

The most notable differences involve genes associated with epithelial differentiation, cell adhesion, and tissue organization. In particular, **KRT14, KRT6B, DSG3, CLCA2, and several SERPINB family members** provide interesting biological leads for further investigation.

Some of these genes have previously been studied as markers distinguishing lung adenocarcinoma from lung squamous cell carcinoma. Their expression in our tumor sample is therefore noteworthy, particularly given the adenocarcinoma diagnosis described in the associated publication.

Nevertheless, these findings do not establish a squamous histological phenotype. They should be interpreted as exploratory observations rather than evidence of a specific tumor subtype or molecular mechanism.

Additional samples, statistical differential expression analysis, and functional enrichment analyses would be required to determine whether these expression patterns represent reproducible biological features of lung adenocarcinoma.

## 6. References

1. **Ohno, S.-I., et al. (2022).** Nuclear microRNAs release paused Pol II via the DDX21-CDK9 complex. *Cell Reports*, 39(2), 110673.  
   https://doi.org/10.1016/j.celrep.2022.110673  
   **Relevance:** Original publication associated with the GSE133206 dataset.

2. **Xiao, J., Lu, X., Chen, X., Zou, Y., Liu, A., Li, W., He, B., He, S., & Chen, Q. (2017).** Eight potential biomarkers for distinguishing between lung adenocarcinoma and squamous cell carcinoma. *Oncotarget*, 8(42), 71759–71771.  
   https://doi.org/10.18632/oncotarget.17606  
   **Relevance:** Identifies DSG3, KRT6B, CLCA2, and SERPINB13 among potential molecular markers distinguishing lung adenocarcinoma from squamous cell carcinoma.

3. **Dong, Y., Li, S., Sun, X., Wang, Y., Lu, T., Wo, Y., Leng, X., Kong, D., & Jiao, W. (2020).** Desmoglein 3 and Keratin 14 for Distinguishing Between Lung Adenocarcinoma and Lung Squamous Cell Carcinoma. *OncoTargets and Therapy*, 13, 11111–11124.  
   https://doi.org/10.2147/OTT.S270398  
   **Relevance:** Investigates DSG3 and KRT14 as potential markers for distinguishing lung adenocarcinoma from lung squamous cell carcinoma.

4. **Petty, R. D., Kerr, K. M., Murray, G. I., Nicolson, M. C., Rooney, P. H., Bissett, D., & Collie-Duguid, E. S. R. (2006).** Tumor transcriptome reveals the predictive and prognostic impact of lysosomal protease inhibitors in non-small-cell lung cancer. *Journal of Clinical Oncology*, 24(11), 1729–1744.  
   https://doi.org/10.1200/JCO.2005.03.3399  
   **Relevance:** Investigates SERPINB3 expression in non-small-cell lung cancer and its association with chemotherapy response and prognosis.

5. **National Center for Biotechnology Information (NCBI).** Gene Expression Omnibus: GSE133206.  
   https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE133206  
   **Relevance:** Source of the RNA-seq dataset analyzed in this project.

---

*The references provide biological context for selected genes and expression patterns. They do not independently validate the expression differences observed in the two samples analyzed in this project.*
