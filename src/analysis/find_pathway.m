function [path, distance, path_proteins] = find_pathway(G, start_protein, end_protein)
% FIND_PATHWAY Discover disease signaling pathway using Dijkstra's algorithm

    fprintf('==============================================\n');
    fprintf('PATHWAY DISCOVERY - DIJKSTRA ALGORITHM\n');
    fprintf('==============================================\n\n');

    if ischar(start_protein) || isstring(start_protein)
        start_idx = find(strcmp(G.Nodes.Name, start_protein), 1);
        if isempty(start_idx), error('Start protein "%s" not found', start_protein); end
    else
        start_idx = start_protein;
    end

    if ischar(end_protein) || isstring(end_protein)
        end_idx = find(strcmp(G.Nodes.Name, end_protein), 1);
        if isempty(end_idx), error('End protein "%s" not found', end_protein); end
    else
        end_idx = end_protein;
    end

    fprintf('[2/3] Computing shortest pathway...\n');
    [path, distance] = shortestpath(G, start_idx, end_idx);

    if isempty(path)
        fprintf('❌ NO PATHWAY FOUND\n');
        path_proteins = {};
        distance = Inf;
    else
        path_proteins = G.Nodes.Name(path);
        fprintf('\n✓ PATHWAY FOUND\n');
        fprintf('Hops: %d, Distance: %.4f\n', length(path), distance);
    end
end
