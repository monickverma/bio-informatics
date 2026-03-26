function fig = visualize_network(G, importance, top_n, save_path)
% VISUALIZE_NETWORK Interactive visualization of protein interaction network

    fprintf('==============================================\n');
    fprintf('NETWORK VISUALIZATION\n');
    fprintf('==============================================\n\n');

    if nargin < 3 || isempty(top_n), top_n = 10; end
    if nargin < 4, save_path = ''; end

    if numnodes(G) > 500
        fprintf('   Network is large, sampling subgraph...\n');
        [bins, bin_sizes] = conncomp(G);
        [~, largest_comp_idx] = max(bin_sizes);
        nodes_to_keep = find(bins == largest_comp_idx);
        if length(nodes_to_keep) > 500
            sampled_nodes = randsample(nodes_to_keep, 500);
            G_plot = subgraph(G, sampled_nodes);
            importance_plot = importance(sampled_nodes);
        else
            G_plot = subgraph(G, nodes_to_keep);
            importance_plot = importance(nodes_to_keep);
        end
    else
        G_plot = G;
        importance_plot = importance;
    end

    fig = figure('Position', [100 100 1400 900], 'Color', 'w', 'Visible', 'off');
    % Plot with uniform color — NodeCData conflicts with highlight(NodeColor), so use plain NodeColor
    h = plot(G_plot, 'Layout', 'force', ...
        'MarkerSize', 5, ...
        'NodeColor', [0.3 0.55 0.9], ...
        'EdgeColor', [0.75 0.75 0.75], ...
        'EdgeAlpha', 0.25, ...
        'LineWidth', 0.3);
    title(sprintf('Protein-Protein Interaction Network\n%d nodes, %d edges', numnodes(G_plot), numedges(G_plot)));

    % Highlight top N biomarker nodes in red
    [~, top_indices] = maxk(importance_plot, min(top_n, numnodes(G_plot)));
    highlight(h, top_indices, 'NodeColor', 'r', 'MarkerSize', 12);

    if ~isempty(save_path)
        fprintf('   Saving figure to: %s\n', save_path);
        exportgraphics(fig, save_path, 'Resolution', 300);
    end
end
