function [features, explained, coeff] = extract_features(gene_data, n_components)
% EXTRACT_FEATURES PCA dimensionality reduction for gene expression data
%
% INPUTS:
%   gene_data     - Gene expression matrix (genes × samples)
%   n_components  - Number of principal components to extract
%
% OUTPUTS:
%   features  - Reduced feature matrix (samples × n_components)
%   explained - Percentage of variance explained by each component
%   coeff     - PCA coefficients (loadings)
%
% EXAMPLE:
%   [features, variance] = extract_features(gene_matrix, 50);

fprintf('==============================================\n');
fprintf('FEATURE EXTRACTION - PCA ANALYSIS\n');
fprintf('==============================================\n\n');

% % 1. VALIDATE INPUTS fprintf('[1/4] Validating inputs...\n');

[ n_genes, n_samples ] = size(gene_data);
fprintf('   Input dimensions: %d genes × %d samples\n', n_genes, n_samples);

% Check if n_components is valid max_components = min(n_genes, n_samples);
if n_components
  > max_components
          warning('Requested %d components, but maximum is %d. Adjusting...',
                  ... n_components, max_components);
n_components = max_components;
end

    fprintf('   Extracting %d principal components\n', n_components);

% % 2. TRANSPOSE DATA FOR PCA % PCA expects samples as rows,
    genes as columns fprintf('[2/4] Transposing data for PCA...\n');
gene_data_transposed =
    gene_data';  % Now: samples × genes

    % %
    3. PERFORM PCA fprintf(
        '[3/4] Performing PCA (this may take a moment)...\n');

try % Perform PCA % coeff : loadings(genes × components) %
                            score : principal component
                                    scores(samples × components) %
                                    latent : eigenvalues(variance of each PC) %
                                             explained
    : percentage variance explained[coeff, score, latent, ~, explained] =
    pca(gene_data_transposed);

fprintf('   ✓ PCA computation complete\n');
catch ME error('PCA failed: %s', ME.message);
end

    % Extract top N components features = score( :, 1 : n_components);
coeff = coeff( :, 1 : n_components);
explained = explained(1 : n_components);

% % 4. ANALYZE RESULTS fprintf('[4/4] Analyzing variance explained...\n\n');

total_variance = sum(explained);
cumulative_variance = cumsum(explained);

fprintf('--- Variance Analysis ---\n');
fprintf('Components extracted:    %d\n', n_components);
fprintf('Total variance captured: %.2f%%\n', total_variance);
fprintf('Samples:                 %d\n', size(features, 1));
fprintf('Features per sample:     %d\n', size(features, 2));

fprintf('\nTop 10 Principal Components:\n');
fprintf('PC#\tVariance\tCumulative\n');
fprintf('---\t--------\t----------\n');
    for
      i = 1 : min(10, n_components)
                  fprintf('%2d\t%6.2f%%\t\t%6.2f%%\n', i, explained(i),
                          cumulative_variance(i));
    end

            % Elbow detection suggestion if n_components >=
        10 first_10_variance = sum(explained(1 : 10));
    fprintf('\n💡 TIP: First 10 components explain %.2f%% variance\n',
            first_10_variance);

    % Find elbow point(where variance drops below 2 %) elbow_idx =
        find(explained < 2, 1);
    if
      ~isempty(elbow_idx) &&
          elbow_idx >
              1 fprintf(
                  '💡 TIP: Consider using %d components (elbow at %.2f%% cumulative variance)\n',
                  ... elbow_idx - 1, cumulative_variance(elbow_idx - 1));
    end end

        % %
        SUMMARY fprintf('\n==============================================\n');
    fprintf('✓ FEATURE EXTRACTION COMPLETE\n');
    fprintf('==============================================\n');
    fprintf('Reduced %d genes → %d features\n', n_genes, n_components);
    fprintf('Dimensionality reduction: %.1f%%\n',
            100 * (1 - n_components / n_genes));
    fprintf('==============================================\n\n');
    end
