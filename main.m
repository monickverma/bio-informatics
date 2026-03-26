% BIOINFORMATICS DISEASE PREDICTION SYSTEM
clc;
clearvars;
close all;
addpath(genpath('src'));

fprintf('\n\n');
fprintf('   BIOINFORMATICS DISEASE PREDICTION SYSTEM                     \n');
fprintf('\n\n');

% STEP 1 : LOAD DATA
fprintf('STEP 1: Loading data...\n');
ppi_file = 'data/raw/9606.protein.links.v12.0.txt';
gene_file = 'data/raw/gene_expression_clean.txt';
label_file = '';

[ppi_clean, gene_clean, labels] = load_and_clean(ppi_file, gene_file, label_file);
if ~exist('ppi_clean','var') || ~exist('gene_clean','var')
    error('Data loading failed: expected variables ppi_clean and gene_clean.');
end
save('data/processed/cleaned_data.mat', 'ppi_clean', 'gene_clean', 'labels');

% STEP 2 : BUILD NETWORK
fprintf('STEP 2: Building network...\n');
G = build_network(ppi_clean.protein1, ppi_clean.protein2, ppi_clean.combined_score);
save('results/models/protein_network.mat', 'G');

% STEP 3 : ANALYZE NETWORK
fprintf('STEP 3: Analyzing network...\n');
results = analyze_network(G);
save('results/network_analysis.mat', 'results');

% STEP 4 : PATHWAY DISCOVERY
fprintf('STEP 4: Discovering pathways...\n');
if numnodes(G) >= 2 && isfield(results, 'top_proteins') && length(results.top_proteins) >= 2
    protein_A = results.top_proteins{1};
    protein_B = results.top_proteins{2};
    [path, distance, path_proteins] = find_pathway(G, protein_A, protein_B);
    save('results/example_pathway.mat', 'path', 'distance', 'path_proteins');
end

% STEP 5 : FEATURE EXTRACTION
fprintf('STEP 5: Extracting features...\n');
n_components = 50;
[features, explained, coeff] = extract_features(gene_clean, n_components);
save('data/processed/pca_features.mat', 'features', 'explained', 'coeff');

% STEP 6 : MACHINE LEARNING
if ~isempty(labels)
    fprintf('STEP 6: Training models...\n');
    [model, accuracy, predictions, test_labels, metrics] = train_classifier(features, labels, 'svm');
    save('results/models/disease_prediction_model.mat', 'model', 'metrics', 'accuracy');

    [model_rf, accuracy_rf, ~, ~, metrics_rf] = train_classifier(features, labels, 'randomforest');
    fprintf('SVM Accuracy: %.2f%%, RF Accuracy: %.2f%%\n', accuracy * 100, accuracy_rf * 100);
else
    fprintf('STEP 6: Skipped (no labels)\n');
end

% STEP 7 : VISUALIZATION
fprintf('STEP 7: Creating visualizations...\n');

% Ensure output directories exist
if ~exist('results/graphs', 'dir'),   mkdir('results/graphs');   end
if ~exist('results/models', 'dir'),   mkdir('results/models');   end
if ~exist('results/reports', 'dir'),  mkdir('results/reports');  end
if ~exist('data/processed', 'dir'),   mkdir('data/processed');   end

fig1 = visualize_network(G, results.degree, 20, 'results/graphs/network_visualization.png');
fig2 = plot_heatmap(gene_clean, labels, 'results/graphs/gene_heatmap.png');

% STEP 8 : GENERATE REPORT
fprintf('STEP 8: Generating report...\n');
report_file = 'results/reports/analysis_summary.txt';
[rep_dir, ~, ~] = fileparts(report_file);
if ~isempty(rep_dir) && ~exist(rep_dir, 'dir')
    mkdir(rep_dir);
end
fid = fopen(report_file, 'w');
if fid == -1
    warning('Could not open report file for writing: %s', report_file);
else
    fprintf(fid, 'BIOINFORMATICS ANALYSIS SUMMARY\n\n');
    fprintf(fid, 'PPI Interactions: %d\n', height(ppi_clean));
    fprintf(fid, 'Network Nodes: %d\n', numnodes(G));
    fprintf(fid, 'Network Edges: %d\n', numedges(G));
    fprintf(fid, '\nTop 10 Biomarkers:\n');
    if isfield(results, 'top_proteins') && ~isempty(results.top_proteins)
        for i = 1:min(10, length(results.top_proteins))
            fprintf(fid, '%d. %s\n', i, char(results.top_proteins{i}));
        end
    else
        fprintf(fid, 'No top proteins available.\n');
    end
    fclose(fid);
end

fprintf('\nPIPELINE COMPLETE\n');
fprintf('Results saved to results/\n\n');
