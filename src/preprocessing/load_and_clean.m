function [ppi_clean, gene_clean, labels] = load_and_clean(ppi_path, gene_path, label_path)
% LOAD_AND_CLEAN Load and preprocess biological datasets
%
% INPUTS:
%   ppi_path    - Path to protein-protein interaction file (STRING format)
%   gene_path   - Path to gene expression matrix file
%   label_path  - Path to disease labels file (optional)
%
% OUTPUTS:
%   ppi_clean   - Cleaned PPI table with columns: protein1, protein2, combined_score
%   gene_clean  - Normalized gene expression matrix
%   labels      - Disease labels vector (empty if not provided)
%
% EXAMPLE:
%   [ppi, gene, labels] = load_and_clean('data/raw/9606.protein.links.v12.0', ...
%                                         'data/raw/gene_expression_clean.txt', ...
%                                         'data/labels/disease_labels.csv');

    fprintf('==============================================\n');
    fprintf('LOADING AND PREPROCESSING BIOLOGICAL DATA\n');
    fprintf('==============================================\n\n');
    
    %% 1. LOAD PROTEIN-PROTEIN INTERACTION DATA
    fprintf('[1/4] Loading PPI data from: %s\n', ppi_path);
    
    % STRING database format: protein1 protein2 combined_score
    % Due to large file size (6GB), we'll use optimized loading
    opts = detectImportOptions(ppi_path, 'FileType', 'text');
    opts.Delimiter = ' ';
    
    % Read only first 3 columns to save memory
    if width(opts) > 3
        opts.SelectedVariableNames = opts.VariableNames(1:3);
    end
    
    try
        ppi_data = readtable(ppi_path, opts);
        fprintf('   ✓ Loaded %d protein interactions\n', height(ppi_data));
    catch ME
        error('Failed to load PPI data: %s', ME.message);
    end
    
    % Standardize column names
    if width(ppi_data) == 3
        ppi_data.Properties.VariableNames = {'protein1', 'protein2', 'combined_score'};
    end
    
    %% 2. CLEAN PPI DATA
    fprintf('[2/4] Cleaning PPI data...\n');
    
    % Remove missing values
    ppi_clean = rmmissing(ppi_data);
    fprintf('   - Removed %d rows with missing values\n', height(ppi_data) - height(ppi_clean));
    
    % Remove duplicate interactions
    original_size = height(ppi_clean);
    ppi_clean = unique(ppi_clean, 'rows');
    fprintf('   - Removed %d duplicate interactions\n', original_size - height(ppi_clean));
    
    % Filter low-confidence interactions (score < 400)
    ppi_clean = ppi_clean(ppi_clean.combined_score >= 400, :);
    fprintf('   - Filtered to %d high-confidence interactions (score ≥ 400)\n', height(ppi_clean));
    
    % Convert scores to 0-1 range for graph weights
    ppi_clean.combined_score = ppi_clean.combined_score / 1000;
    
    %% 3. LOAD AND NORMALIZE GENE EXPRESSION DATA
    fprintf('[3/4] Loading gene expression data from: %s\n', gene_path);
    
    try
        gene_data = readmatrix(gene_path);
        fprintf('   ✓ Loaded expression matrix: %d genes × %d samples\n', ...
                size(gene_data, 1), size(gene_data, 2));
    catch ME
        error('Failed to load gene expression data: %s', ME.message);
    end
    
    % Remove rows with all NaN or zeros
    valid_rows = ~all(isnan(gene_data) | gene_data == 0, 2);
    gene_data = gene_data(valid_rows, :);
    fprintf('   - Removed %d inactive genes\n', sum(~valid_rows));
    
    % Normalize gene expression (range normalization: 0-1)
    fprintf('   - Normalizing gene expression...\n');
    gene_clean = normalize(gene_data, 'range');
    
    % Alternative: Z-score normalization (uncomment if needed)
    % gene_clean = normalize(gene_data, 'zscore');
    
    %% 4. LOAD DISEASE LABELS (OPTIONAL)
    if nargin < 3 || isempty(label_path)
        fprintf('[4/4] No disease labels provided (skipping)\n');
        labels = [];
    else
        fprintf('[4/4] Loading disease labels from: %s\n', label_path);
        try
            labels = readmatrix(label_path);
            
            % If labels file has multiple columns, take the last one
            if size(labels, 2) > 1
                labels = labels(:, end);
            end
            
            fprintf('   ✓ Loaded labels for %d samples\n', length(labels));
            
            % Validate labels match samples
            if length(labels) ~= size(gene_clean, 2)
                warning('Label count (%d) does not match sample count (%d)', ...
                        length(labels), size(gene_clean, 2));
            end
        catch ME
            warning('Failed to load labels: %s. Continuing without labels.', ME.message);
            labels = [];
        end
    end
    
    %% SUMMARY
    fprintf('\n==============================================\n');
    fprintf('✓ DATA PREPROCESSING COMPLETE\n');
    fprintf('==============================================\n');
    fprintf('PPI Network: %d interactions, %d unique proteins\n', ...
            height(ppi_clean), length(unique([ppi_clean.protein1; ppi_clean.protein2])));
    fprintf('Gene Matrix: %d genes × %d samples\n', size(gene_clean, 1), size(gene_clean, 2));
    fprintf('Labels:      %d samples\n', length(labels));
    fprintf('==============================================\n\n');
end
