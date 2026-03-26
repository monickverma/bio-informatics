function G = build_network(protein1, protein2, weights)
% BUILD_NETWORK Construct protein-protein interaction network as MATLAB graph
%
% INPUTS:
%   protein1 - Cell array or table column of first protein IDs
%   protein2 - Cell array or table column of second protein IDs
%   weights  - Numeric array of interaction confidence scores (0-1)
%
% OUTPUT:
%   G - MATLAB graph object representing PPI network

    fprintf('==============================================\n');
    fprintf('BUILDING PROTEIN INTERACTION NETWORK\n');
    fprintf('==============================================\n\n');

    %% 1. VALIDATE INPUTS
    fprintf('[1/3] Validating inputs...\n');
    if istable(protein1), protein1 = protein1{:, 1}; end
    if istable(protein2), protein2 = protein2{:, 1}; end
    if istable(weights), weights = weights{:, 1}; end

    if length(protein1) ~= length(protein2) || length(protein1) ~= length(weights)
        error('Input arrays must have same length');
    end

    fprintf('   ✓ Processing %d interactions\n', length(protein1));

    %% 2. BUILD GRAPH
    fprintf('[2/3] Constructing graph structure...\n');
    G = graph(protein1, protein2, weights);
    % Remove self-loops (edges where source == target)
    self_loops = findedge(G, 1:numnodes(G), 1:numnodes(G));
    self_loop_ids = self_loops(self_loops > 0);
    if ~isempty(self_loop_ids)
        G = rmedge(G, self_loop_ids);
    end

    fprintf('   ✓ Created graph with %d nodes and %d edges\n', numnodes(G), numedges(G));

    %% 3. COMPUTE BASIC STATISTICS
    fprintf('[3/3] Computing network statistics...\n');
    max_edges = numnodes(G) * (numnodes(G) - 1) / 2;
    density = numedges(G) / max_edges;
    avg_degree = mean(degree(G));
    [bins, bin_sizes] = conncomp(G);
    num_communities = max(bins);
    largest_component = max(bin_sizes);

    fprintf('\n--- Network Statistics ---\n');
    fprintf('Nodes (Proteins):       %d\n', numnodes(G));
    fprintf('Edges (Interactions):   %d\n', numedges(G));
    fprintf('Network Density:        %.6f\n', density);
    fprintf('Average Degree:         %.2f\n', avg_degree);
    fprintf('Connected Components:   %d\n', num_communities);
    fprintf('Largest Component:      %d nodes (%.1f%%)\n', largest_component, 100 * largest_component / numnodes(G));

    fprintf('\n==============================================\n');
    fprintf('✓ NETWORK CONSTRUCTION COMPLETE\n');
    fprintf('==============================================\n\n');
end
