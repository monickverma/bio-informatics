function G =
    build_network(protein1, protein2, weights) %
            BUILD_NETWORK Construct protein -
        protein interaction network as MATLAB graph % % INPUTS : % protein1 -
        Cell array or
    table column of first protein IDs % protein2 - Cell array or
    table column of second protein IDs % weights -
        Numeric array of interaction confidence scores(0 - 1) % % OUTPUT : % G -
        MATLAB graph object representing PPI network % % EXAMPLE : % G =
        build_network(ppi_data.protein1, ppi_data.protein2,
                      ppi_data.combined_score);

fprintf('==============================================\n');
fprintf('BUILDING PROTEIN INTERACTION NETWORK\n');
fprintf('==============================================\n\n');

% % 1. VALIDATE INPUTS fprintf('[1/3] Validating inputs...\n');

% Convert table variables to arrays if needed if istable (protein1) protein1 =
protein1{ :, 1};
end if istable (protein2) protein2 = protein2{ :, 1};
end if istable (weights) weights = weights{ :, 1};
end

    % Check lengths match if length (protein1) ~=
    length(protein2) || length(protein1) ~=
        length(weights) error('Input arrays must have same length');
end

    fprintf('   ✓ Processing %d interactions\n', length(protein1));

% % 2. BUILD GRAPH fprintf('[2/3] Constructing graph structure...\n');

% Create weighted undirected graph %
    Note : STRING protein IDs are like
           "9606.ENSP00000000233" G = graph(protein1, protein2, weights);

% Remove self - loops(proteins interacting with themselves) G = rmselfloops(G);

fprintf('   ✓ Created graph with %d nodes and %d edges\n', numnodes(G),
        numedges(G));

% %
    3. COMPUTE
        BASIC STATISTICS fprintf('[3/3] Computing network statistics...\n');

% Network density max_edges = numnodes(G) * (numnodes(G) - 1) / 2;
density = numedges(G) / max_edges;

% Average degree avg_degree = mean(degree(G));

% Connected components[bins, bin_sizes] = conncomp(G);
num_components = max(bins);
largest_component = max(bin_sizes);

fprintf('\n--- Network Statistics ---\n');
fprintf('Nodes (Proteins):       %d\n', numnodes(G));
fprintf('Edges (Interactions):   %d\n', numedges(G));
fprintf('Network Density:        %.6f\n', density);
fprintf('Average Degree:         %.2f\n', avg_degree);
fprintf('Connected Components:   %d\n', num_components);
fprintf('Largest Component:      %d nodes (%.1f%%)\n', ... largest_component,
        100 * largest_component / numnodes(G));

% % SUMMARY fprintf('\n==============================================\n');
fprintf('✓ NETWORK CONSTRUCTION COMPLETE\n');
fprintf('==============================================\n\n');
end
