function fig = plot_heatmap(gene_data, sample_labels, save_path)
% PLOT_HEATMAP Gene expression heatmap visualization

    fprintf('==============================================\n');
    fprintf('GENE EXPRESSION HEATMAP\n');
    fprintf('==============================================\n\n');

    if nargin < 2, sample_labels = []; end
    if nargin < 3, save_path = ''; end

    [n_genes, n_samples] = size(gene_data);
    
    if n_genes > 100
        fprintf('   Selecting top 100 most variable genes...\n');
        gene_variance = var(gene_data, 0, 2);
        [~, var_indices] = maxk(gene_variance, 100);
        gene_data_plot = gene_data(var_indices, :);
    else
        gene_data_plot = gene_data;
    end

    fig = figure('Position', [100 100 1200 800], 'Color', 'w', 'Visible', 'off');
    h = heatmap(gene_data_plot, 'GridVisible', 'off');
    h.Title = 'Gene Expression Heatmap';
    h.YLabel = 'Genes';
    h.XLabel = 'Samples';

    if ~isempty(save_path)
        fprintf('   Saving figure to: %s\n', save_path);
        exportgraphics(fig, save_path, 'Resolution', 300);
    end
end
