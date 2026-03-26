%% MODULE TESTING SCRIPT
%  Tests each component individually before running the full pipeline

clear; clc; close all;
addpath(genpath('src'));

fprintf('\n╔════════════════════════════════════════════════════════════════╗\n');
fprintf('║   MODULE TESTING SUITE                                         ║\n');
fprintf('╚════════════════════════════════════════════════════════════════╝\n\n');

tests_passed = 0;
tests_failed = 0;
test_names = {};
test_results = {};

%% TEST 1: Data Loading
fprintf('TEST 1: Data Loading Module\n');
try
    [ppi, gene, labels] = load_and_clean('data/raw/9606.protein.links.v12.0.txt', 'data/raw/gene_expression_clean.txt', '');
    assert(istable(ppi), 'PPI data should be a table');
    assert(isnumeric(gene), 'Gene data should be numeric');
    fprintf('✓ TEST 1 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Data Loading';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 1 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Data Loading';
    test_results{end+1} = 'FAIL';
end

%% TEST 2: Network Construction
fprintf('\nTEST 2: Network Construction Module\n');
try
    G = build_network(ppi.protein1, ppi.protein2, ppi.combined_score);
    assert(isa(G, 'graph'), 'Output should be a graph object');
    assert(numnodes(G) > 0, 'Graph should have nodes');
    fprintf('✓ TEST 2 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Network Construction';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 2 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Network Construction';
    test_results{end+1} = 'FAIL';
end

%% TEST 3: Network Analysis
fprintf('\nTEST 3: Network Analysis Module\n');
try
    results = analyze_network(G);
    assert(isstruct(results), 'Output should be a structure');
    assert(isfield(results, 'degree'), 'Should have degree field');
    assert(isfield(results, 'top_proteins'), 'Should have top_proteins field');
    fprintf('✓ TEST 3 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Network Analysis';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 3 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Network Analysis';
    test_results{end+1} = 'FAIL';
end

%% TEST 4: Pathway Discovery
fprintf('\nTEST 4: Pathway Discovery Module\n');
try
    if length(results.top_proteins) >= 2
        protein_A = results.top_proteins{1};
        protein_B = results.top_proteins{2};
        [path, distance, path_proteins] = find_pathway(G, protein_A, protein_B);
        assert(~isempty(path), 'Path should be found');
        fprintf('✓ TEST 4 PASSED\n');
        tests_passed = tests_passed + 1;
        test_names{end+1} = 'Pathway Discovery';
        test_results{end+1} = 'PASS';
    else
        fprintf('⚠ TEST 4 SKIPPED: Not enough proteins\n');
        test_names{end+1} = 'Pathway Discovery';
        test_results{end+1} = 'SKIP';
    end
catch ME
    fprintf('✗ TEST 4 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Pathway Discovery';
    test_results{end+1} = 'FAIL';
end

%% TEST 5: Feature Extraction
fprintf('\nTEST 5: Feature Extraction Module\n');
try
    [features, explained, coeff] = extract_features(gene, 20);
    assert(size(features, 2) == 20, 'Feature count mismatch');
    fprintf('✓ TEST 5 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Feature Extraction';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 5 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Feature Extraction';
    test_results{end+1} = 'FAIL';
end

%% TEST 6: Machine Learning
fprintf('\nTEST 6: Machine Learning Module\n');
try
    synthetic_labels = randi([0, 1], size(features, 1), 1);
    [model, accuracy, predictions, test_labels, metrics] = train_classifier(features, synthetic_labels, 'svm');
    assert(~isempty(model), 'Model should not be empty');
    fprintf('✓ TEST 6 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Machine Learning';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 6 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Machine Learning';
    test_results{end+1} = 'FAIL';
end

%% TEST 7: Visualization
fprintf('\nTEST 7: Visualization Modules\n');
try
    fig1 = visualize_network(G, results.degree, 10);
    close(fig1);
    fig2 = plot_heatmap(gene, synthetic_labels);
    close(fig2);
    fprintf('✓ TEST 7 PASSED\n');
    tests_passed = tests_passed + 1;
    test_names{end+1} = 'Visualization';
    test_results{end+1} = 'PASS';
catch ME
    fprintf('✗ TEST 7 FAILED: %s\n', ME.message);
    tests_failed = tests_failed + 1;
    test_names{end+1} = 'Visualization';
    test_results{end+1} = 'FAIL';
end

fprintf('\n--- TEST SUMMARY ---\n');
fprintf('Passed: %d, Failed: %d\n', tests_passed, tests_failed);
