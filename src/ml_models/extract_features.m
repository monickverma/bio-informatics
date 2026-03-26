function [features, explained, coeff] = extract_features(gene_data, n_components)
% EXTRACT_FEATURES PCA dimensionality reduction for gene expression data
%
% INPUTS:
%   gene_data     - Gene expression matrix (genes x samples)
%   n_components  - Number of principal components to extract

    fprintf('==============================================\n');
    fprintf('FEATURE EXTRACTION - PCA ANALYSIS\n');
    fprintf('==============================================\n\n');

    [n_genes, n_samples] = size(gene_data);
    fprintf('   Input dimensions: %d genes x %d samples\n', n_genes, n_samples);

    max_components = min(n_genes, n_samples);
    if n_components > max_components
        warning('Requested %d components, but maximum is %d. Adjusting...', n_components, max_components);
        n_components = max_components;
    end

    fprintf('   Extracting %d principal components...\n', n_components);
    gene_data_transposed = gene_data'; % samples x genes

    try
        [coeff, score, latent, ~, explained] = pca(gene_data_transposed);
        fprintf('   ✓ PCA computation complete\n');
    catch ME
        error('PCA failed: %s', ME.message);
    end

    features = score(:, 1:n_components);
    coeff = coeff(:, 1:n_components);
    explained = explained(1:n_components);

    fprintf('--- Variance Analysis ---\n');
    fprintf('Total variance captured: %.2f%%\n', sum(explained));
    fprintf('Reduced %d genes -> %d features\n', n_genes, n_components);
    fprintf('==============================================\n\n');
end
