function results = analyze_network(G)
% ANALYZE_NETWORK Comprehensive network topology analysis
%
% INPUT:
%   G - MATLAB graph object (protein interaction network)
%
% OUTPUT:
%   results - Structure containing centrality measures and top biomarkers

    fprintf('==============================================\n');
    fprintf('NETWORK ANALYSIS - IDENTIFYING BIOMARKERS\n');
    fprintf('==============================================\n\n');

    %% 1. CENTRALITY ANALYSIS
    fprintf('[1/5] Computing centrality measures...\n');

    fprintf('   - Degree centrality...\n');
    results.degree = centrality(G, 'degree');

    % Betweenness is O(N*E) — too slow for large graphs; skip if too big
    if numnodes(G) <= 5000
        fprintf('   - Betweenness centrality...\n');
        results.betweenness = centrality(G, 'betweenness');
    else
        fprintf('   - Betweenness centrality skipped (network too large, using degree proxy)\n');
        results.betweenness = results.degree;
    end

    % Closeness also very slow on large disconnected graphs
    if numnodes(G) <= 5000
        fprintf('   - Closeness centrality...\n');
        results.closeness = centrality(G, 'closeness');
    else
        fprintf('   - Closeness centrality skipped (network too large, using degree proxy)\n');
        results.closeness = results.degree;
    end

    fprintf('   - PageRank scores...\n');
    results.pagerank = centrality(G, 'pagerank');

    fprintf('   ✓ Centrality analysis complete\n');

    %% 2. COMMUNITY DETECTION
    fprintf('[2/5] Detecting protein communities...\n');
    [bins, bin_sizes] = conncomp(G);
    results.communities = bins;
    fprintf('   ✓ Identified %d connected components\n', max(bins));
    fprintf('   - Largest: %d nodes\n', max(bin_sizes));

    %% 3. RANK BIOMARKERS
    fprintf('[3/5] Ranking biomarker proteins...\n');

    % Safe normalize: avoid NaN when all values are identical
    norm_degree   = safe_normalize(results.degree);
    norm_between  = safe_normalize(results.betweenness);
    norm_close    = safe_normalize(results.closeness);
    norm_pagerank = safe_normalize(results.pagerank);

    composite_score = 0.4*norm_degree + 0.3*norm_pagerank + 0.2*norm_between + 0.1*norm_close;

    [~, idx] = sort(composite_score, 'descend');
    top_n = min(10, length(idx));
    top_indices = idx(1:top_n);

    results.top_proteins = G.Nodes.Name(top_indices);
    results.top_scores   = composite_score(top_indices);

    fprintf('\n--- Top 10 Candidate Biomarker Proteins ---\n');
    for i = 1:top_n
        fprintf('%2d. %s (Score: %.4f, Degree: %d)\n', ...
            i, results.top_proteins{i}, results.top_scores(i), results.degree(top_indices(i)));
    end

    %% 4. HUB PROTEINS
    fprintf('\n[4/5] Identifying hub proteins...\n');
    threshold = prctile(results.degree, 95);
    hub_indices = find(results.degree > threshold);
    results.hub_proteins = G.Nodes.Name(hub_indices);
    fprintf('   ✓ Found %d hub proteins (degree > %.0f)\n', length(hub_indices), threshold);

    %% 5. SUMMARY
    fprintf('\n==============================================\n');
    fprintf('✓ NETWORK ANALYSIS COMPLETE\n');
    fprintf('==============================================\n\n');
end

function v = safe_normalize(x)
% Normalize to [0,1]; return zeros if all values are equal (avoids NaN)
    mn = min(x); mx = max(x);
    if mx - mn < eps
        v = zeros(size(x));
    else
        v = (x - mn) / (mx - mn);
    end
end
