function results = analyze_network(G)
% ANALYZE_NETWORK Comprehensive network topology analysis
%
% INPUT:
%   G - MATLAB graph object (protein interaction network)
%
% OUTPUT:
%   results - Structure containing:
%       .degree         - Degree centrality for each node
%       .betweenness    - Betweenness centrality for each node
%       .closeness      - Closeness centrality for each node
%       .pagerank       - PageRank scores for each node
%       .communities    - Community assignments for each node
%       .top_proteins   - Cell array of top 10 biomarker proteins
%       .hub_proteins   - Cell array of network hub proteins
%
% EXAMPLE:
%   results = analyze_network(G);
% disp(results.top_proteins);

fprintf('==============================================\n');
fprintf('NETWORK ANALYSIS - IDENTIFYING BIOMARKERS\n');
fprintf('==============================================\n\n');

% % 1. CENTRALITY ANALYSIS fprintf('[1/5] Computing centrality measures...\n');

% Degree centrality(number of direct interactions)
        fprintf('   - Degree centrality...\n');
results.degree = centrality(G, 'degree');

% Betweenness centrality(how often a protein lies on shortest paths)
        fprintf('   - Betweenness centrality...\n');
results.betweenness = centrality(G, 'betweenness');

% Closeness centrality(average distance to all other proteins)
        fprintf('   - Closeness centrality...\n');
results.closeness = centrality(G, 'closeness');

    % PageRank (Google's algorithm - identifies influential proteins)
    fprintf('   - PageRank scores...\n');
    results.pagerank = centrality(G, 'pagerank');
    
    fprintf('   ✓ Centrality analysis complete\n');
    
    %% 2. COMMUNITY DETECTION
    fprintf('[2/5] Detecting protein communities/modules...\n');
    
    [bins, bin_sizes] = conncomp(G);
    results.communities = bins;
    
    num_communities = max(bins);
    fprintf('   ✓ Identified %d connected components\n', num_communities);
    fprintf('   - Largest component: %d proteins (%.1f%%)\n', ...
            max(bin_sizes), 100*max(bin_sizes)/numnodes(G));
    
    %% 3. IDENTIFY TOP BIOMARKER PROTEINS
    fprintf('[3/5] Ranking biomarker proteins...\n');
    
    % Combine multiple centrality measures for robust ranking
    % Normalize each measure to 0-1 range
    norm_degree = normalize(results.degree, 'range');
    norm_between = normalize(results.betweenness, 'range');
    norm_close = normalize(results.closeness, 'range');
    norm_pagerank = normalize(results.pagerank, 'range');
    
    % Composite score (weighted average)
    composite_score = 0.4*norm_degree + 0.3*norm_pagerank + ...
                      0.2*norm_between + 0.1*norm_close;
    
    % Find top 10 proteins
    [~, idx] = sort(composite_score, 'descend');
    top_indices = idx(1:min(10, length(idx)));
    
    results.top_proteins = G.Nodes.Name(top_indices);
    results.top_scores = composite_score(top_indices);
    
    fprintf('\n--- Top 10 Candidate Biomarker Proteins ---\n');
    for i = 1:length(top_indices)
        protein_name = char(results.top_proteins(i));
        fprintf('%2d. %s (Score: %.4f, Degree: %d)\n', ...
                i, protein_name, results.top_scores(i), results.degree(top_indices(i)));
    end
    
    %% 4. IDENTIFY HUB PROTEINS
    fprintf('\n[4/5] Identifying hub proteins...\n');
    
    % Hubs defined as proteins with degree > 95th percentile
    degree_threshold = prctile(results.degree, 95);
    hub_indices = find(results.degree > degree_threshold);
    
    results.hub_proteins = G.Nodes.Name(hub_indices);
    results.hub_threshold = degree_threshold;
    
    fprintf('   ✓ Found %d hub proteins (degree > %.0f)\n', ...
            length(hub_indices), degree_threshold);
    
    %% 5. NETWORK CLUSTERING
    fprintf('[5/5] Computing clustering coefficient...\n');
    
    % Not available for weighted graphs in MATLAB, so compute on binary version
    G_binary = graph(G.Edges.EndNodes(:,1), G.Edges.EndNodes(:,2));
    
    % Average clustering coefficient (measure of network modularity)
    if numnodes(G_binary) > 0
        try
            % This might be slow for large networks
            clust_coef = mean(clustering_coefficient(G_binary));
            results.clustering_coefficient = clust_coef;
            fprintf('   ✓ Average clustering coefficient: %.4f\n', clust_coef);
        catch
            fprintf('   ! Clustering coefficient computation skipped (too large)\n');
            results.clustering_coefficient = NaN;
        end
    end
    
    %% SUMMARY
    fprintf('\n==============================================\n');
    fprintf('✓ NETWORK ANALYSIS COMPLETE\n');
    fprintf('==============================================\n');
    fprintf('Identified %d biomarker candidates\n', length(results.top_proteins));
    fprintf('Identified %d hub proteins\n', length(results.hub_proteins));
    fprintf('==============================================\n\n');
end

function coefs = clustering_coefficient(G)
    % Helper function to compute local clustering coefficient
    % For large graphs, this can be slow
    
    n = numnodes(G);
    coefs = zeros(n, 1);
    
    for i = 1:n
        neighbors = neighbors(G, i);
        k = length(neighbors);
        
        if k < 2
            coefs(i) = 0;
            continue;
        end
        
        % Count edges among neighbors
        edges_among_neighbors = 0;
        for j = 1:k
            for l = (j+1):k
                if findedge(G, neighbors(j), neighbors(l)) > 0
                    edges_among_neighbors = edges_among_neighbors + 1;
                end
            end
        end
        
        % Clustering coefficient = actual edges / possible edges
        possible_edges = k * (k-1) / 2;
        coefs(i) = edges_among_neighbors / possible_edges;
    end
end
