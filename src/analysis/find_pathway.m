function[path, distance, path_proteins] =
    find_pathway(G, start_protein, end_protein) %
            FIND_PATHWAY Discover disease signaling
                pathway using Dijkstra's algorithm %
            % INPUTS : % G -
        MATLAB graph object(protein interaction network) % start_protein -
        Source protein name or
    node index % end_protein - Target protein name or
    node index % % OUTPUTS : % path -
        Vector of node indices along the shortest path % distance -
        Total weighted distance of the path % path_proteins -
        Cell array of protein names along the path % %
            EXAMPLE : % [ path, dist, proteins ] =
        find_pathway(G, 'TP53', 'BRCA1');

fprintf('==============================================\n');
fprintf('PATHWAY DISCOVERY - DIJKSTRA ALGORITHM\n');
fprintf('==============================================\n\n');

% % 1. VALIDATE INPUTS fprintf('[1/3] Validating protein names...\n');

% Check if inputs are node indices or protein names if ischar (start_protein) ||
    isstring(start_protein) % Find node index from protein name start_idx =
    find(strcmp(G.Nodes.Name, start_protein));
if isempty (start_idx)
  error('Start protein "%s" not found in network', start_protein);
end fprintf('   ✓ Found start protein: %s (Node %d)\n', start_protein,
            start_idx);
else start_idx = start_protein;
start_protein = G.Nodes.Name{start_idx};
end

    if ischar (end_protein) ||
    isstring(end_protein) % Find node index from protein name end_idx =
    find(strcmp(G.Nodes.Name, end_protein));
if isempty (end_idx)
  error('End protein "%s" not found in network', end_protein);
end fprintf('   ✓ Found end protein: %s (Node %d)\n', end_protein, end_idx);
else end_idx = end_protein;
end_protein = G.Nodes.Name{end_idx};
end

    % %
    2. COMPUTE SHORTEST PATH
        fprintf('[2/3] Computing shortest pathway (Dijkstra)...\n');

% Use built - in MATLAB shortestpath(implements Dijkstra)[path, distance] =
    shortestpath(G, start_idx, end_idx);

% % 3. ANALYZE RESULTS fprintf('[3/3] Analyzing pathway...\n');

if isempty (path)
  fprintf('\n❌ NO PATHWAY FOUND\n');
fprintf('Proteins %s and %s are not connected in the network\n',
        ... char(start_protein), char(end_protein));
fprintf('They may be in different connected components\n\n');

path_proteins = {};
distance = Inf;
return;
end

    % Extract protein names along the path path_proteins = G.Nodes.Name(path);

fprintf('\n✓ PATHWAY FOUND\n');
fprintf('==============================================\n');
fprintf('Start:    %s\n', char(path_proteins{1}));
fprintf('End:      %s\n', char(path_proteins{end}));
fprintf('Hops:     %d proteins\n', length(path));
fprintf('Distance: %.4f (weighted)\n', distance);
fprintf('==============================================\n');

fprintf('\nPathway Sequence:\n');
    for
      i = 1 : length(path_proteins)
                  fprintf('%2d. %s\n', i, char(path_proteins{i}));

    % Show edge weight if not last protein if i < length(path) edge_id =
        findedge(G, path(i), path(i + 1));
    edge_weight = G.Edges.Weight(edge_id);
    fprintf('    ↓ (interaction strength: %.3f)\n', edge_weight);
    end end

        fprintf('\n==============================================\n\n');
    end
