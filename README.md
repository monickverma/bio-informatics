# MATLAB Bioinformatics Disease Prediction System

## 🎯 Project Overview

A comprehensive MATLAB-based system for analyzing protein-protein interaction networks, discovering disease biomarkers, and predicting disease outcomes using machine learning.

### Key Features
- **Network Analysis**: Build and analyze protein interaction networks from STRING database
- **Pathway Discovery**: Find disease signaling pathways using Dijkstra's algorithm
- **Biomarker Identification**: Identify key proteins using multiple centrality measures
- **Machine Learning**: Predict disease outcomes using SVM, Random Forest, or KNN
- **Visualization**: Professional network graphs and gene expression heatmaps

---

## 📋 Requirements

### MATLAB Toolboxes (Required)
- **Statistics and Machine Learning Toolbox**
- **Bioinformatics Toolbox**
- **Parallel Computing Toolbox** (optional, for performance)

Check installed toolboxes:
```matlab
ver
```

### System Requirements
- MATLAB R2020a or later
- At least 8 GB RAM (16 GB recommended for large networks)
- 10 GB disk space for datasets and results

---

## 📁 Project Structure

```
Bioinformatics_Project/
├── data/
│   ├── raw/                          # Your original datasets go here
│   │   ├── 9606.protein.links.v12.0  # STRING PPI data
│   │   ├── GSE15852_series_matrix    # GEO gene expression
│   │   └── gene_expression_clean.txt # Cleaned expression matrix
│   ├── processed/                     # Auto-generated processed data
│   └── labels/                        # Disease labels (optional)
├── src/
│   ├── preprocessing/
│   │   └── load_and_clean.m          # Data loading and cleaning
│   ├── network/
│   │   └── build_network.m           # Network construction
│   ├── analysis/
│   │   ├── analyze_network.m         # Network analysis
│   │   └── find_pathway.m            # Pathway discovery
│   ├── ml_models/
│   │   ├── extract_features.m        # PCA feature extraction
│   │   └── train_classifier.m        # ML model training
│   └── visualization/
│       ├── visualize_network.m       # Network visualization
│       └── plot_heatmap.m            # Gene heatmap
├── results/
│   ├── graphs/                        # Output visualizations
│   ├── models/                        # Trained models
│   └── reports/                       # Analysis reports
└── main.m                             # Master execution script
```

---

## 🚀 Quick Start

### 1. Setup
```matlab
% Navigate to project directory
cd('c:\Users\KIIT\projects\matlab\Bioinformatics_Project')

% Add source directories to MATLAB path
addpath(genpath('src'));
```

### 2. Run Complete Pipeline
```matlab
% Execute the master script
main
```

This will:
1. Load and preprocess your datasets
2. Build protein interaction network
3. Analyze network topology
4. Discover disease pathways
5. Extract features using PCA
6. Train machine learning models (if labels provided)
7. Generate visualizations
8. Create summary report

### 3. View Results
After completion:
- **Visualizations**: `results/graphs/`
- **Models**: `results/models/`
- **Report**: `results/reports/analysis_summary.txt`

---

## 📊 Dataset Information

### You Already Have:

✅ **Protein-Protein Interactions**
- File: `data/raw/9606.protein.links.v12.0`
- Source: STRING database v12.0
- Size: ~6 GB
- Content: Human protein interactions with confidence scores

✅ **Gene Expression Data**
- Files: `GSE15852_series_matrix`, `gene_expression_clean.txt`
- Source: NCBI GEO
- Size: ~15 MB
- Content: 22,283 genes × 86 samples

### Optional: Disease Labels

To enable machine learning predictions, create a labels file:

**Format**: CSV or TXT file with one label per sample

Example (`data/labels/disease_labels.csv`):
```
0
1
1
0
...
```

Where:
- `0` = Healthy
- `1` = Diseased

Number of labels must match number of samples (86 in your case).

---

## 🔬 Module Usage

### Individual Module Examples

#### Load Data
```matlab
[ppi, gene, labels] = load_and_clean(...
    'data/raw/9606.protein.links.v12.0', ...
    'data/raw/gene_expression_clean.txt', ...
    'data/labels/disease_labels.csv');
```

#### Build Network
```matlab
G = build_network(ppi.protein1, ppi.protein2, ppi.combined_score);
```

#### Analyze Network
```matlab
results = analyze_network(G);
disp(results.top_proteins);  % View top biomarkers
```

#### Find Pathway
```matlab
[path, dist, proteins] = find_pathway(G, 'ProteinA_ID', 'ProteinB_ID');
```

#### Feature Extraction
```matlab
[features, variance_explained] = extract_features(gene, 50);
```

#### Train Model
```matlab
[model, accuracy] = train_classifier(features, labels, 'svm');
```

---

## 📈 Expected Outputs

After running the pipeline, you'll have:

1. **Network Statistics**
   - Number of proteins and interactions
   - Network density and connectivity
   - Community structure

2. **Biomarker Candidates**
   - Top 10-20 important proteins
   - Hub proteins (highly connected)
   - Ranked by composite centrality score

3. **Disease Pathways**
   - Shortest paths between key proteins
   - Signaling cascade visualization

4. **Feature Matrix**
   - PCA-reduced gene expression features
   - Variance explained by each component

5. **ML Model** (if labels provided)
   - Trained classifier
   - Accuracy: typically 70-90%
   - Precision, recall, F1-score
   - Confusion matrix

6. **Visualizations**
   - Protein network graph
   - Gene expression heatmap
   - High-resolution PNG files

---

## ⚙️ Configuration Options

### Adjust Network Filtering
In `main.m`, modify PPI confidence threshold:
```matlab
% In load_and_clean.m, line ~40
ppi_clean = ppi_clean(ppi_clean.combined_score >= 400, :);
% Change 400 to desired threshold (0-1000)
```

### Change PCA Components
```matlab
% In main.m, STEP 5
n_components = 50;  % Increase for more features, decrease for faster training
```

### Try Different ML Models
```matlab
% In main.m, STEP 6
train_classifier(features, labels, 'svm');           % Support Vector Machine
train_classifier(features, labels, 'randomforest');  % Random Forest
train_classifier(features, labels, 'knn');           % K-Nearest Neighbors
```

---

## 🐛 Troubleshooting

### Out of Memory Error
**Problem**: Dataset too large for available RAM

**Solutions**:
1. Filter more aggressively (increase PPI threshold to 700+)
2. Sample a subset of proteins
3. Use Parallel Computing Toolbox with `parfor`

### Graph Won't Plot
**Problem**: Protein names don't match

**Solution**: Check protein ID format in STRING database (e.g., `9606.ENSP00000000233`)

### Low ML Accuracy (<60%)
**Solutions**:
1. Increase PCA components (try 100-200)
2. Try different ML model (`randomforest` often performs better)
3. Check data quality and label balance

### Loading Takes Forever
**Problem**: 6 GB PPI file is slow to load

**Current**: Already optimized with `detectImportOptions` and selective column reading

**Tip**: First run will be slow; subsequent runs can use processed data from `data/processed/`

---

## 📚 Citation

If you use this system in your research, please cite:

**Datasets**:
- **STRING**: Szklarczyk et al. (2021), Nucleic Acids Research
- **GEO**: Edgar et al. (2002), Nucleic Acids Research

---

## 🎓 Learning Resources

### Understanding the Algorithms

**Network Analysis**:
- **Centrality**: Identifies important proteins based on connection patterns
- **Dijkstra's Algorithm**: Finds shortest paths for disease propagation
- **Community Detection**: Groups proteins into functional modules

**Machine Learning**:
- **PCA**: Reduces dimensionality while preserving variance
- **SVM**: Creates optimal decision boundary between classes
- **Random Forest**: Ensemble of decision trees for robust prediction

### Biological Interpretation

**High Centrality Proteins**:
- Likely essential for cellular function
- Potential disease biomarkers
- Drug target candidates

**Disease Pathways**:
- Show how disease signals propagate
- Identify intervention points
- Reveal mechanistic insights

---

## 🔧 Advanced Customization

### Custom Normalization
Edit `load_and_clean.m`:
```matlab
% Change from range normalization
gene_clean = normalize(gene_data, 'range');

% To Z-score normalization
gene_clean = normalize(gene_data, 'zscore');
```

### Custom Centrality Weights
Edit `analyze_network.m`:
```matlab
% Adjust composite score formula
composite_score = 0.4*norm_degree + 0.3*norm_pagerank + ...
                  0.2*norm_between + 0.1*norm_close;
% Change weights based on your research goals
```

---

## 📞 Support

For issues or questions:
1. Check documentation in `/docs`
2. Review MATLAB error messages carefully
3. Verify dataset formats match requirements

---

## 📝 License

This project is for educational and research purposes.

Datasets have their own licenses:
- STRING: CC BY 4.0
- GEO: Public domain

---

## ✅ Next Steps

1. **Run the pipeline**: Execute `main.m`
2. **Explore results**: Check `results/` folder
3. **Validate biomarkers**: Compare with literature
4. **Create labels**: Enable ML predictions
5. **Customize**: Adjust parameters for your specific research

---

**Happy analyzing! 🧬🔬**
