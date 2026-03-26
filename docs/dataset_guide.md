# Dataset Acquisition Guide

## Complete guide for obtaining biological datasets for the bioinformatics pipeline

---

## 📁 Dataset 1: Protein-Protein Interactions (PPI)

### ✅ **You Already Have This**

**File**: `data/raw/9606.protein.links.v12.0`  
**Size**: ~6 GB  
**Format**: Space-delimited text file

**Columns**:
- `protein1`: First protein ID (format: `9606.ENSP00000000233`)
- `protein2`: Second protein ID
- `combined_score`: Interaction confidence (0-1000)

### If You Need to Download Again:

1. Go to: [https://string-db.org/cgi/download](https://string-db.org/cgi/download)
2. Select organism: **Homo sapiens** (9606)
3. Download: **protein.links.v12.0.txt.gz**
4. Extract to: `data/raw/`
5. Rename to: `9606.protein.links.v12.0`

---

## 📁 Dataset 2: Gene Expression Data

### ✅ **You Already Have This**

**Files**:
- `data/raw/GSE15852_series_matrix` (~15 MB)
- `data/raw/gene_expression_clean.txt` (cleaned version)

**Dimensions**: 22,283 genes × 86 samples

### If You Need Different Gene Expression Data:

#### Option A: NCBI GEO Database

1. Go to: [https://www.ncbi.nlm.nih.gov/geo/](https://www.ncbi.nlm.nih.gov/geo/)
2. Search for disease of interest (examples):
   - "breast cancer gene expression"
   - "alzheimer gene expression"
   - "diabetes microarray"
3. Look for datasets with:
   - **GPL** platform (microarray or RNA-seq)
   - **GSE** series (study with samples)
   - Good sample size (>50 samples recommended)
4. Download:
   - Click on dataset
   - Go to "Download family" → "Series Matrix File(s)"
   - Extract `.txt.gz` file
5. Save to: `data/raw/`

#### Option B: The Cancer Genome Atlas (TCGA)

1. Go to: [https://portal.gdc.cancer.gov/](https://portal.gdc.cancer.gov/)
2. Select cancer type
3. Download RNA-seq expression data
4. Convert to matrix format (genes × samples)

#### Option C: ArrayExpress

1. Go to: [https://www.ebi.ac.uk/arrayexpress/](https://www.ebi.ac.uk/arrayexpress/)
2. Search for experiment
3. Download processed data matrix
4. Save as CSV or TXT

---

## 📁 Dataset 3: Disease Labels

### ⚠ **You Need to Create/Obtain This for ML**

**Purpose**: Enable machine learning disease prediction  
**Format**: Simple text file with one label per sample

### Option A: Extract from GEO Metadata

If your GEO dataset includes disease information:

1. Open `GSE15852_series_matrix` in text editor
2. Look for sample annotations (lines starting with `!Sample_characteristics`)
3. Find disease status (e.g., "disease state: cancer" or "disease state: normal")
4. Create labels file manually:
   ```
   0    # Sample 1: healthy
   1    # Sample 2: diseased
   1    # Sample 3: diseased
   0    # Sample 4: healthy
   ...
   ```
5. Save as: `data/labels/disease_labels.csv`

### Option B: Use Public Labeled Datasets

**Recommended Sources**:

#### 1. **Breast Cancer (TCGA-BRCA)**
- URL: [TCGA GDC Portal](https://portal.gdc.cancer.gov/)
- Samples: ~1,000
- Labels: Tumor vs Normal

#### 2. **Leukemia Classification**
- Dataset: **Golub et al. (1999)** - Classic ML dataset
- Samples: 72
- Labels: ALL vs AML leukemia types
- Download: [UCI ML Repository](https://archive.ics.uci.edu/ml/datasets/Leukemia)

#### 3. **Alzheimer's Disease**
- GEO: Search "GSE1297" or "GSE5281"
- Labels: AD vs Control

#### 4. **Diabetes**
- GEO: Search "diabetes microarray"
- Labels: Diabetic vs Non-diabetic

### Option C: Create Synthetic Labels (For Testing)

If you just want to test the pipeline:

```matlab
% Create random labels for your 86 samples
n_samples = 86;
labels = randi([0, 1], n_samples, 1);
writematrix(labels, 'data/labels/test_labels.csv');
```

**Note**: Synthetic labels will give ~50% accuracy (random), but will test the pipeline.

---

## 📐 Data Format Requirements

### PPI Data Format

**Required columns**:
1. Protein 1 ID (string)
2. Protein 2 ID (string)
3. Interaction score (numeric, 0-1000)

**Accepted formats**: CSV, TSV, space-delimited

**Example**:
```
9606.ENSP00000000233 9606.ENSP00000272298 700
9606.ENSP00000000233 9606.ENSP00000253401 900
9606.ENSP00000000442 9606.ENSP00000270625 650
```

### Gene Expression Format

**Required**: Matrix with genes as rows, samples as columns

**Accepted formats**: TXT, CSV

**Example** (transposed view for readability):
```
Gene1  Sample1  Sample2  Sample3  ...
Gene2  0.452    0.891    0.234    ...
Gene3  1.234    0.567    0.890    ...
...
```

### Labels Format

**Required**: One label per sample, same order as gene expression columns

**Accepted values**: 
- Binary: 0/1 or -1/1
- Multi-class: 0,1,2,3...

**Example**:
```
0
1
1
0
...
```

---

## 🔍 Validating Your Datasets

### Quick Validation Script

```matlab
% Check PPI data
ppi = readtable('data/raw/9606.protein.links.v12.0');
fprintf('PPI rows: %d\n', height(ppi));
fprintf('PPI columns: %d\n', width(ppi));

% Check gene expression
gene = readmatrix('data/raw/gene_expression_clean.txt');
fprintf('Genes: %d\n', size(gene, 1));
fprintf('Samples: %d\n', size(gene, 2));

% Check labels
labels = readmatrix('data/labels/disease_labels.csv');
fprintf('Labels: %d\n', length(labels));

% Verify match
if length(labels) == size(gene, 2)
    fprintf('✓ Labels match samples!\n');
else
    fprintf('✗ Warning: Label count mismatch\n');
end
```

---

## 💾 Recommended Folder Organization

```
data/
├── raw/
│   ├── 9606.protein.links.v12.0          # STRING PPI (6GB)
│   ├── GSE15852_series_matrix            # Original GEO file
│   └── gene_expression_clean.txt         # Cleaned expression
├── labels/
│   └── disease_labels.csv                # Your labels
└── processed/
    └── (auto-generated files)
```

---

## 🚨 Common Issues

### Issue 1: File Too Large
**Problem**: PPI file is 6 GB

**Solution**: The code already handles this with optimized loading. If still problematic:
```matlab
% In load_and_clean.m, add row limit for testing
opts.DataLines = [2, 100000];  % Load first 100k rows only
```

### Issue 2: Wrong File Format
**Problem**: Data won't load

**Check**:
- File encoding (should be UTF-8)
- Delimiter (space, tab, or comma)
- Header rows (STRING has no header)

### Issue 3: Sample Mismatch
**Problem**: Labels don't match samples

**Solution**: 
1. Count samples: `size(gene, 2)`
2. Create exactly that many labels
3. Ensure same order

---

## 📚 Additional Resources

### Databases
- **STRING**: https://string-db.org
- **GEO**: https://www.ncbi.nlm.nih.gov/geo/
- **TCGA**: https://portal.gdc.cancer.gov/
- **ArrayExpress**: https://www.ebi.ac.uk/arrayexpress/
- **DisGeNET**: https://www.disgenet.org
- **BioGRID**: https://thebiogrid.org

### File Format Converters
- **GEO2R**: Convert GEO data online
- **Bioconductor** (R): Advanced preprocessing
- **MATLAB bioinformatics toolbox**: Built-in readers

---

## ✅ Dataset Checklist

Before running `main.m`, verify:

- [ ] PPI file exists in `data/raw/`
- [ ] Gene expression file exists in `data/raw/`
- [ ] Labels file exists in `data/labels/` (optional but recommended)
- [ ] File paths in `main.m` are correct
- [ ] Files are not corrupted (try opening in text editor)
- [ ] Number of labels matches number of samples

---

**You're all set!** 🎉

Your datasets are ready to use. Run `main.m` to start the analysis.
