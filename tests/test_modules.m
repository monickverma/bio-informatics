% % == == == == == == == == == == == == == == == == == == == == == == == == ==
    == == == == == == == == == == ==
    % MODULE TESTING SCRIPT %
        Tests each component individually before running the full pipeline %
    == == == == == == == == == == == == == == == == == == == == == == == == ==
    == == == == == == == == == == ==

    clear;
clc;
close all;

fprintf('\n');
fprintf('╔════════════════════════════════════════════════════════════════╗\n');
fprintf('║   MODULE TESTING SUITE                                         ║\n');
fprintf('╚════════════════════════════════════════════════════════════════╝\n');
fprintf('\n');

% Add source directories to path addpath(genpath('src'));

% Test results tracker tests_passed = 0;
tests_failed = 0;
test_names = {};
test_results = {};

% %
    TEST 1
    : Data Loading fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 1: Data Loading Module\n');
fprintf('════════════════════════════════════════\n');

try % Test with small subset first fprintf('Loading data...\n');
[ ppi, gene, labels ] =
    load_and_clean(... 'data/raw/9606.protein.links.v12.0',
                   ... 'data/raw/gene_expression_clean.txt', ...
        '');
% Empty labels path

    % Validate outputs assert(istable(ppi), 'PPI data should be a table');
assert(isnumeric(gene), 'Gene data should be numeric');
assert(~isempty(ppi), 'PPI data should not be empty');
assert(~isempty(gene), 'Gene data should not be empty');

fprintf('✓ TEST 1 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Data Loading';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 1 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Data Loading';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 2
    : Network
          Construction fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 2: Network Construction Module\n');
fprintf('════════════════════════════════════════\n');

try fprintf('Building network...\n');
G = build_network(ppi.protein1, ppi.protein2, ppi.combined_score);

% Validate graph assert(isa(G, 'graph'), 'Output should be a graph object');
assert(numnodes(G) > 0, 'Graph should have nodes');
assert(numedges(G) > 0, 'Graph should have edges');

% Test graph properties test_degree = degree(G);
assert(length(test_degree) == numnodes(G), 'Degree vector length mismatch');

fprintf('✓ TEST 2 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Network Construction';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 2 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Network Construction';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 3
    : Network Analysis fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 3: Network Analysis Module\n');
fprintf('════════════════════════════════════════\n');

try fprintf('Analyzing network...\n');
results = analyze_network(G);

% Validate results structure assert(isstruct(results),
                                    'Output should be a structure');
assert(isfield(results, 'degree'), 'Should have degree field');
assert(isfield(results, 'betweenness'), 'Should have betweenness field');
assert(isfield(results, 'closeness'), 'Should have closeness field');
assert(isfield(results, 'top_proteins'), 'Should have top_proteins field');

% Validate result values assert(length(results.degree) == numnodes(G),
                                'Degree length mismatch');
assert(~isempty(results.top_proteins), 'Top proteins should not be empty');

fprintf('  Top biomarker: %s\n', char(results.top_proteins{1}));
fprintf('✓ TEST 3 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Network Analysis';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 3 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Network Analysis';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 4
    : Pathway Discovery fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 4: Pathway Discovery Module\n');
fprintf('════════════════════════════════════════\n');

try fprintf('Finding pathway between top 2 proteins...\n');

if length (results.top_proteins)
  >= 2 protein_A = results.top_proteins{1};
protein_B = results.top_proteins{2};

[ path, distance, path_proteins ] = find_pathway(G, protein_A, protein_B);

% Validate pathway assert(~isempty(path), 'Path should be found');
assert(distance >= 0, 'Distance should be non-negative');
assert(length(path_proteins) == length(path), 'Path proteins length mismatch');

fprintf('  Pathway length: %d proteins\n', length(path));
fprintf('✓ TEST 4 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Pathway Discovery';
test_results{end + 1} = 'PASS';
else fprintf('⚠ TEST 4 SKIPPED: Not enough proteins\n');
test_names{end + 1} = 'Pathway Discovery';
test_results{end + 1} = 'SKIP';
end catch ME fprintf('✗ TEST 4 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Pathway Discovery';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 5
    : Feature
          Extraction fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 5: Feature Extraction Module\n');
fprintf('════════════════════════════════════════\n');

try fprintf('Extracting features with PCA...\n');

n_comp = 20;  % Use fewer components for testing
    [features, explained, coeff] = extract_features(gene, n_comp);

% Validate features assert(isnumeric(features), 'Features should be numeric');
assert(size(features, 2) == n_comp, 'Feature count mismatch');
assert(size(features, 1) == size(gene, 2), 'Sample count mismatch');
assert(length(explained) == n_comp, 'Explained variance length mismatch');
assert(sum(explained) > 0 && sum(explained) <= 100,
       'Invalid variance explained');

fprintf('  Variance explained: %.2f%%\n', sum(explained));
fprintf('✓ TEST 5 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Feature Extraction';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 5 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Feature Extraction';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 6 : Machine Learning(if labels available)
                 fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 6: Machine Learning Module\n');
fprintf('════════════════════════════════════════\n');

% Create synthetic labels for testing
fprintf('Creating synthetic labels for testing...\n');
n_samples = size(features, 1);
synthetic_labels = randi([ 0, 1 ], n_samples, 1);

try fprintf('Training classifier...\n');

[ model, accuracy, predictions, test_labels, metrics ] =
    ... train_classifier(features, synthetic_labels, 'svm');

% Validate model outputs assert(~isempty(model), 'Model should not be empty');
assert(accuracy >= 0 && accuracy <= 1, 'Accuracy should be between 0 and 1');
assert(length(predictions) == length(test_labels),
       'Prediction length mismatch');
assert(isstruct(metrics), 'Metrics should be a structure');

fprintf('  Model accuracy: %.2f%%\n', accuracy * 100);
fprintf('✓ TEST 6 PASSED (with synthetic labels)\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Machine Learning';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 6 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Machine Learning';
test_results{end + 1} = 'FAIL';
end

    % %
    TEST 7
    : Visualization fprintf('\n════════════════════════════════════════\n');
fprintf('TEST 7: Visualization Modules\n');
fprintf('════════════════════════════════════════\n');

try fprintf('Testing network visualization...\n');
fig1 = visualize_network(G, results.degree, 10);
assert(ishandle(fig1), 'Network figure should be valid');
close(fig1);

fprintf('Testing heatmap visualization...\n');
fig2 = plot_heatmap(gene, synthetic_labels);
assert(ishandle(fig2), 'Heatmap figure should be valid');
close(fig2);

fprintf('✓ TEST 7 PASSED\n');
tests_passed = tests_passed + 1;
test_names{end + 1} = 'Visualization';
test_results{end + 1} = 'PASS';
catch ME fprintf('✗ TEST 7 FAILED: %s\n', ME.message);
tests_failed = tests_failed + 1;
test_names{end + 1} = 'Visualization';
test_results{end + 1} = 'FAIL';
end

    % % SUMMARY fprintf('\n\n');
fprintf('╔════════════════════════════════════════════════════════════════╗\n');
fprintf('║   TEST SUMMARY                                                 ║\n');
fprintf('╚════════════════════════════════════════════════════════════════╝\n');
fprintf('\n');

fprintf('Total Tests:   %d\n', tests_passed + tests_failed);
fprintf('Tests Passed:  %d ✓\n', tests_passed);
fprintf('Tests Failed:  %d ✗\n', tests_failed);
fprintf('Success Rate:  %.1f%%\n\n',
        100 * tests_passed / (tests_passed + tests_failed));

fprintf('--- Individual Test Results ---\n');
fprintf('%-30s %s\n', 'Test Name', 'Result');
fprintf('%-30s %s\n', '─────────────────────────────', '──────');
for
  i = 1 : length(test_names) if strcmp (test_results{i}, 'PASS') marker = '✓';
elseif strcmp(test_results{i}, 'FAIL') marker = '✗';
else marker = '⊘';
end fprintf('%-30s %s %s\n', test_names{i}, marker, test_results{i});
end

    fprintf('\n');
if tests_failed
  == 0 fprintf('🎉 ALL TESTS PASSED! System is ready to use.\n');
fprintf('   Run main.m to execute the full pipeline.\n');
else fprintf('⚠ SOME TESTS FAILED. Please fix issues before running main.m\n');
end fprintf('\n');
