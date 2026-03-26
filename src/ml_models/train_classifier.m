function [model, accuracy, predictions, test_labels, metrics] = train_classifier(features, labels, model_type)
% TRAIN_CLASSIFIER Train disease prediction model
%
% INPUTS:
%   features - Feature matrix (samples x features)
%   labels   - Disease labels (0 = healthy, 1 = diseased)
%   model_type - 'svm', 'randomforest', or 'knn'

    fprintf('==============================================\n');
    fprintf('MACHINE LEARNING - DISEASE PREDICTION\n');
    fprintf('==============================================\n\n');

    if nargin < 3, model_type = 'svm'; end
    [n_samples, n_features] = size(features);
    
    if n_samples ~= length(labels)
        error('Number of samples (%d) must match number of labels (%d)', n_samples, length(labels));
    end

    fprintf('   Samples: %d, Features: %d\n', n_samples, n_features);

    %% 2. SPLIT DATA
    fprintf('[2/5] Splitting data (80%% train / 20%% test)...\n');
    rng(42); 
    cv = cvpartition(labels, 'HoldOut', 0.2);
    X_train = features(training(cv), :);
    y_train = labels(training(cv));
    X_test = features(test(cv), :);
    y_test = labels(test(cv));

    %% 3. TRAIN MODEL
    fprintf('[3/5] Training %s classifier...\n', upper(model_type));
    switch lower(model_type)
        case 'svm'
            model = fitcsvm(X_train, y_train, 'KernelFunction', 'rbf', 'Standardize', true);
        case 'randomforest'
            model = TreeBagger(100, X_train, y_train, 'Method', 'classification');
        case 'knn'
            model = fitcknn(X_train, y_train, 'NumNeighbors', 5, 'Standardize', true);
        otherwise
            error('Unknown model type: %s', model_type);
    end

    %% 4. EVALUATE
    fprintf('[4/5] Evaluating on test set...\n');
    if strcmp(model_type, 'randomforest')
        predictions_cell = predict(model, X_test);
        predictions = str2double(predictions_cell);
    else
        predictions = predict(model, X_test);
    end

    accuracy = sum(predictions == y_test) / length(y_test);
    cm = confusionmat(y_test, predictions);
    
    metrics.confusion_matrix = cm;
    metrics.accuracy = accuracy;
    test_labels = y_test;

    fprintf('Test Accuracy: %.2f%%\n', accuracy * 100);
    fprintf('==============================================\n\n');
end
