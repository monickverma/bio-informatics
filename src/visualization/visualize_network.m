function fig =
    visualize_network(G, importance, top_n, save_path) %
        VISUALIZE_NETWORK Interactive visualization of protein interaction
            network %
        % INPUTS : % G -
    MATLAB graph object % importance -
    Node importance scores(e.g., degree centrality) % top_n -
    (Optional)Number of top nodes to highlight(default : 10) % save_path -
    (Optional)Path to save figure % % OUTPUT : % fig -
    Figure handle % % EXAMPLE : % visualize_network(G, results.degree, 20);

fprintf('==============================================\n');
fprintf('NETWORK VISUALIZATION\n');
fprintf('==============================================\n\n');

% Default parameters if nargin < 3 || isempty(top_n) top_n = 10;
end if nargin < 4 save_path = '';
end

    % %
    1. PREPARE
        VISUALIZATION fprintf('[1/3] Preparing network visualization...\n');

% For very large networks,
    sample a subgraph if numnodes (G) >
        500 fprintf(
            '   Network is large (%d nodes), sampling largest component...\n',
            numnodes(G));

% Extract largest connected component[bins, bin_sizes] = conncomp(G);
[ ~, largest_comp_idx ] = max(bin_sizes);
nodes_to_keep = find(bins == largest_comp_idx);

% Sample if still too large if length (nodes_to_keep) > 500 sampled_nodes =
    randsample(nodes_to_keep, 500);
G_plot = subgraph(G, sampled_nodes);
importance_plot = importance(sampled_nodes);
else G_plot = subgraph(G, nodes_to_keep);
importance_plot = importance(nodes_to_keep);
end

    fprintf('   Displaying %d nodes (subsampled)\n', numnodes(G_plot));
else G_plot = G;
importance_plot = importance;
end

    % % 2. CREATE VISUALIZATION fprintf('[2/3] Rendering network graph...\n');

fig = figure('Position', [100 100 1400 900], 'Color', 'w');

% Plot with force - directed layout h =
    plot(G_plot, 'Layout', 'force', ... 'NodeCData', importance_plot,
         ... 'MarkerSize', 8, ... 'NodeColor', 'flat', ... 'EdgeColor',
         [0.7 0.7 0.7], ... 'EdgeAlpha', 0.3, ... 'LineWidth', 0.5);

% Colormap and colorbar colormap('jet');
cb = colorbar;
cb.Label.String = 'Node Importance (Centrality)';
cb.Label.FontSize = 12;

% Title title(
      sprintf(
          'Protein-Protein Interaction Network\n%d Proteins, %d Interactions',
          ... numnodes(G_plot), numedges(G_plot)),
      ... 'FontSize', 16, 'FontWeight', 'bold');

% Highlight top N most important proteins[~, top_indices] =
    maxk(importance_plot, min(top_n, numnodes(G_plot)));
highlight(h, top_indices, 'NodeColor', 'r', 'MarkerSize', 14);

% Add legend legend({'Network', sprintf('Top %d Biomarkers',
                                        min(top_n, numnodes(G_plot)))},
                    ... 'Location', 'best', ... 'FontSize', 11);

% Adjust appearance set(gca, 'XTick', [], 'YTick', []);
axis tight;

fprintf('   ✓ Network rendered with %d nodes highlighted\n',
        min(top_n, numnodes(G_plot)));

% %
    3. SAVE FIGURE if ~isempty(save_path)
        fprintf('[3/3] Saving figure to: %s\n', save_path);

% Save as high -
    resolution PNG exportgraphics(fig, save_path, 'Resolution', 300);

fprintf('   ✓ Figure saved\n');
else fprintf('[3/3] Figure displayed (not saved)\n');
end

    fprintf('\n==============================================\n');
fprintf('✓ NETWORK VISUALIZATION COMPLETE\n');
fprintf('==============================================\n\n');
end
