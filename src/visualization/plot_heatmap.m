function fig = plot_heatmap(gene_data, sample_labels, save_path)
% PLOT_HEATMAP Gene expression heatmap visualization
%
% INPUTS:
%   gene_data      - Gene expression matrix (genes × samples)
%   sample_labels  - (Optional) Sample labels for annotation
%   save_path      - (Optional) Path to save figure
%
% OUTPUT:
%   fig - Figure handle
%
% EXAMPLE:
%   plot_heatmap(gene_matrix, labels);

fprintf('==============================================\n');
fprintf('GENE EXPRESSION HEATMAP\n');
fprintf('==============================================\n\n');

% Default parameters if nargin < 2 sample_labels = [];
end if nargin < 3 save_path = '';
end

    % % 1. PREPARE DATA fprintf('[1/3] Preparing heatmap data...\n');

[ n_genes, n_samples ] = size(gene_data);
fprintf('   Input: %d genes × %d samples\n', n_genes, n_samples);

% For large datasets,
    select most variable genes if n_genes >
        100 fprintf(
            '   Selecting top 100 most variable genes for display...\n');

        % Calculate variance across samples for each gene
        gene_variance = var(gene_data, 0, 2);

        % Select top 100 most variable genes[~, var_indices] =
            maxk(gene_variance, 100);
        gene_data_plot = gene_data(var_indices, :);

        fprintf('   Displaying %d genes\n', size(gene_data_plot, 1));
        else gene_data_plot = gene_data;
        end

            % % 2. CREATE HEATMAP fprintf('[2/3] Rendering heatmap...\n');

        fig = figure('Position', [100 100 1200 800], 'Color', 'w');

        % Create heatmap h = heatmap(gene_data_plot, ... 'Colormap',
                                     redblue(256), ... 'GridVisible', 'off');

        % Labels h.Title =
            sprintf('Gene Expression Heatmap\n%d Genes × %d Samples',
                    ... size(gene_data_plot, 1), n_samples);
        h.FontSize = 10;
        h.YLabel = 'Genes';
        h.XLabel = 'Samples';

        % If labels provided,
            annotate samples if ~isempty(sample_labels) &&
                length(sample_labels) == n_samples % Color - code samples by
                                             class unique_labels =
                unique(sample_labels);

        % Create custom x - axis labels with class info x_labels =
            cell(1, n_samples);
        for
          i = 1 : n_samples class_idx =
                      find(unique_labels == sample_labels(i), 1);
        x_labels{i} = sprintf('S%d (C%d)', i, class_idx);
        end h.XDisplayLabels = x_labels;

        fprintf('   ✓ Heatmap annotated with %d classes\n',
                length(unique_labels));
        else fprintf('   ✓ Heatmap created\n');
        end

            % %
            3. SAVE FIGURE if ~isempty(save_path)
                fprintf('[3/3] Saving figure to: %s\n', save_path);

        % Save as high -
            resolution PNG exportgraphics(fig, save_path, 'Resolution', 300);

        fprintf('   ✓ Figure saved\n');
        else fprintf('[3/3] Figure displayed (not saved)\n');
        end

            fprintf('\n==============================================\n');
        fprintf('✓ HEATMAP VISUALIZATION COMPLETE\n');
        fprintf('==============================================\n\n');
        end

            function cmap =
                redblue(m) % RED - BLUE diverging colormap if nargin < 1 m =
                    256;
        end

            % Create diverging colormap : blue->white->red r =
            linspace(0, 1, m / 2);
        g = linspace(0, 1, m / 2);
        b = linspace(1, 1, m / 2);

    cmap1 = [r', g', b'];
    
    r = linspace(1, 1, m/2);
    g = linspace(1, 0, m/2);
    b = linspace(1, 0, m/2);
    
    cmap2 = [r', g', b'];
    
    cmap = [cmap1; cmap2];
end
