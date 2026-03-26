# Quick Reference Guide - MATLAB Bioinformatics System

## 🚀 Quick Start Commands

### Run Complete Pipeline
```matlab
cd('c:\Users\KIIT\projects\matlab\Bioinformatics_Project')
main
```

### Test All Modules
```matlab
cd('c:\Users\KIIT\projects\matlab\Bioinformatics_Project')
tests/test_modules
```

---

## 📋 Module Function Reference

### 1. Data Preprocessing
```matlab
[ppi, gene, labels] = load_and_clean(ppi_path, gene_path, label_path);

% Example:
[ppi, gene, labels] = load_and_clean(...
    'data/raw/9606.protein.links.v12.0', ...
    'data/raw/gene_expression_clean.txt', ...
    'data/labels/disease_labels.csv');
```

**Returns**:
- `ppi`: Cleaned PPI table (protein1, protein2, combined_score)
- `gene`: Normalized gene expression matrix (genes × samples)
- `labels`: Disease labels vector

---

### 2. Network Construction
```matlab
G = build_network(protein1, protein2, weights);

% Example:
G = build_network(ppi.protein1, ppi.protein2, ppi.combined_score);
```

**Returns**: MATLAB graph object

**Properties**:
- `numnodes(G)`: Number of proteins
- `numedges(G)`: Number of interactions
- `degree(G)`: Degree of each node

---

### 3. Network Analysis
```matlab
results = analyze_network(G);

% Access results:
results.degree          % Degree centrality
results.betweenness     % Betweenness centrality
results.closeness       % Closeness centrality
results.pagerank        % PageRank scores
results.communities     % Community assignments
results.top_proteins    % Top 10 biomarkers
results.hub_proteins    % Hub proteins
```

---

### 4. Pathway Discovery
```matlab
[path, distance, path_proteins] = find_pathway(G, start, end);

% Example with protein IDs:
[path, dist, proteins] = find_pathway(G, '9606.ENSP00000123', '9606.ENSP00000456');

% Example with node indices:
[path, dist, proteins] = find_pathway(G, 1, 100);
```

**Returns**:
- `path`: Node indices along shortest path
- `distance`: Total weighted distance
- `path_proteins`: Protein names along path

---

### 5. Feature Extraction
```matlab
[features, explained, coeff] = extract_features(gene_data, n_components);

% Example:
[features, variance] = extract_features(gene, 50);

% Recommended n_components:
% - Small datasets (<100 samples): 20-30
% - Medium datasets (100-500): 50-100
% - Large datasets (>500): 100-200
```

**Returns**:
- `features`: Reduced matrix (samples × components)
- `explained`: Variance explained by each PC (%)
- `coeff`: PCA loadings

---

### 6. Machine Learning
```matlab
[model, accuracy, predictions, test_labels, metrics] = ...
    train_classifier(features, labels, model_type);

% SVM (Recommended for small-medium datasets):
[model, acc] = train_classifier(features, labels, 'svm');

% Random Forest (Better for large datasets):
[model, acc] = train_classifier(features, labels, 'randomforest');

% K-Nearest Neighbors (Fast, good baseline):
[model, acc] = train_classifier(features, labels, 'knn');
```

**Returns**:
- `model`: Trained classifier
- `accuracy`: Test accuracy (0-1)
- `predictions`: Test set predictions
- `test_labels`: Actual test labels
- `metrics`: Structure with precision, recall, F1, confusion matrix

**Making Predictions**:
```matlab
% Load saved model
load('results/models/disease_prediction_model.mat');

% Predict on new samples
new_predictions = predict(model, new_features);
```

---

### 7. Network Visualization
```matlab
fig = visualize_network(G, importance, top_n, save_path);

% Basic usage:
visualize_network(G, results.degree);

% Highlight top 20, save to file:
visualize_network(G, results.pagerank, 20, 'results/graphs/network.png');
```

**Parameters**:
- `importance`: Node importance scores (degree, pagerank, etc.)
- `top_n`: Number of top nodes to highlight (default: 10)
- `save_path`: Optional file path to save figure

---

### 8. Heatmap Visualization
```matlab
fig = plot_heatmap(gene_data, sample_labels, save_path);

% Basic usage:
plot_heatmap(gene);

% With labels and save:
plot_heatmap(gene, labels, 'results/graphs/heatmap.png');
```

**Note**: Automatically selects top 100 most variable genes if input >100

---

## 💾 File Paths

### Input Files
```matlab
% PPI data
'data/raw/9606.protein.links.v12.0'

% Gene expression
'data/raw/gene_expression_clean.txt'
'data/raw/GSE15852_series_matrix'

% Labels (create this)
'data/labels/disease_labels.csv'
```

### Output Files
```matlab
% Processed data
'data/processed/cleaned_data.mat'
'data/processed/pca_features.mat'

% Network
'results/models/protein_network.mat'

% Analysis results
'results/network_analysis.mat'

% Trained models
'results/models/disease_prediction_model.mat'
'results/models/best_model.mat'

% Visualizations
'results/graphs/network_visualization.png'
'results/graphs/gene_heatmap.png'

% Reports
'results/reports/analysis_summary.txt'
```

---

## 🔍 Common Analysis Tasks

### Find Top Biomarkers
```matlab
% Load network analysis
load('results/network_analysis.mat');

% View top 10
disp(results.top_proteins);

% Get specific protein importance
protein_name = '9606.ENSP00000269305';
idx = find(strcmp(G.Nodes.Name, protein_name));
importance = results.degree(idx);
fprintf('Protein %s has degree %d\n', protein_name, importance);
```

### Analyze Specific Pathway
```matlab
% Example: TP53 to BRCA1 pathway
% First, find exact protein IDs in your network
protein_list = G.Nodes.Name;
tp53_candidates = protein_list(contains(protein_list, 'TP53', 'IgnoreCase', true));
brca1_candidates = protein_list(contains(protein_list, 'BRCA1', 'IgnoreCase', true));

% Then find pathway
[path, dist, proteins] = find_pathway(G, tp53_candidates{1}, brca1_candidates{1});
```

### Extract Specific Gene Features
```matlab
% Get PCA loadings for top genes
load('data/processed/pca_features.mat');

% Top contributing genes to PC1
[~, top_gene_idx] = maxk(abs(coeff(:, 1)), 10);
fprintf('Top genes contributing to PC1:\n');
disp(top_gene_idx);
```

### Model Performance Analysis
```matlab
% Load model metrics
load('results/models/disease_prediction_model.mat');

% View confusion matrix
disp('Confusion Matrix:');
disp(metrics.confusion_matrix);

% Per-class performance
fprintf('Class 0 - Precision: %.3f, Recall: %.3f\n', ...
        metrics.precision(1), metrics.recall(1));
fprintf('Class 1 - Precision: %.3f, Recall: %.3f\n', ...
        metrics.precision(2), metrics.recall(2));
```

---

## 🛠️ Customization Examples

### Adjust PPI Confidence Threshold
```matlab
% Edit in load_and_clean.m, line ~40
ppi_clean = ppi_clean(ppi_clean.combined_score >= 700, :);  % Higher threshold
```

### Change Normalization Method
```matlab
% Edit in load_and_clean.m
% From:
gene_clean = normalize(gene_data, 'range');

% To:
gene_clean = normalize(gene_data, 'zscore');  % Z-score normalization
```

### Custom Centrality Scoring
```matlab
% Edit in analyze_network.m, ~line 50
composite_score = 0.5*norm_degree + 0.5*norm_pagerank;  % Equal weights
```

### Different Train/Test Split
```matlab
% Edit in train_classifier.m, line ~30
cv = cvpartition(labels, 'HoldOut', 0.3);  % 70/30 split instead of 80/20
```

---

## ⚡ Performance Tips

### Speed Up for Large Networks
```matlab
% 1. Filter PPI more aggressively (in main.m before building network)
ppi_clean = ppi_clean(ppi_clean.combined_score >= 800, :);

% 2. Use parallel processing (if you have Parallel Computing Toolbox)
parpool;  % Start parallel pool
% Many MATLAB functions auto-parallelize

% 3. Sample large networks
sampled_edges = randsample(height(ppi_clean), 50000);
ppi_clean = ppi_clean(sampled_edges, :);
```

### Reduce Memory Usage
```matlab
% 1. Use fewer PCA components
n_components = 30;  % Instead of 50

% 2. Clear large variables after use
clear gene_data ppi_data;

% 3. Process in batches (advanced)
```

---

## 🐛 Quick Troubleshooting

### Error: "Out of memory"
```matlab
% Reduce network size
ppi_clean = ppi_clean(ppi_clean.combined_score >= 900, :);
```

### Error: "Protein not found"
```matlab
% List all proteins containing keyword
protein_list = G.Nodes.Name;
matches = protein_list(contains(protein_list, 'TP53', 'IgnoreCase', true));
disp(matches);
```

### Error: "Label count mismatch"
```matlab
% Check dimensions
fprintf('Gene samples: %d\n', size(gene_clean, 2));
fprintf('Labels: %d\n', length(labels));

% Fix: Trim labels to match
labels = labels(1:size(gene_clean, 2));
```

### Low Model Accuracy
```matlab
% Try more components
[features, ~] = extract_features(gene_clean, 100);  % Instead of 50

% Try different model
[model, acc] = train_classifier(features, labels, 'randomforest');
```

---

## 📊 Generating Custom Reports

### Export Biomarkers to CSV
```matlab
load('results/network_analysis.mat');

% Create table
biomarker_table = table(results.top_proteins, results.top_scores, ...
                       'VariableNames', {'Protein', 'Score'});

% Save
writetable(biomarker_table, 'results/reports/top_biomarkers.csv');
```

### Export Network Statistics
```matlab
stats = struct();
stats.num_nodes = numnodes(G);
stats.num_edges = numedges(G);
stats.avg_degree = mean(results.degree);
stats.num_communities = max(results.communities);

% Save as JSON (requires json encoding)
json_str = jsonencode(stats);
fid = fopen('results/reports/network_stats.json', 'w');
fprintf(fid, '%s', json_str);
fclose(fid);
```

---

## 📖 Further Reading

- **Graph Theory**: Newman, M.E.J. (2010). Networks: An Introduction
- **Machine Learning**: Bishop, C.M. (2006). Pattern Recognition and Machine Learning
- **Systems Biology**: Barabási, A.L. (2016). Network Science

---

**Need help? Check:**
1. `README.md` - Full documentation
2. `docs/dataset_guide.md` - Dataset information
3. Function headers - Each `.m` file has detailed comments

**Happy analyzing!** 🧬
