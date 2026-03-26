function[model, accuracy, predictions, test_labels,
         metrics] = train_classifier(features, labels, model_type) %
                        TRAIN_CLASSIFIER Train disease prediction model % %
                        INPUTS : % features -
                    Feature matrix(samples × features) % labels -
                    Disease labels(0 = healthy, 1 = diseased) % model_type -
                    (Optional)'svm',
         'randomforest',
         'knn'(default : 'svm') % % OUTPUTS : % model
             - Trained classification model % accuracy
             - Test set accuracy(0 - 1) % predictions
             - Test set predictions % test_labels - Actual test labels % metrics
             - Structure with precision,
         recall, F1 - score, confusion matrix % % EXAMPLE : % [
           model, acc
         ] = train_classifier(features, labels, 'svm');

fprintf('==============================================\n');
fprintf('MACHINE LEARNING - DISEASE PREDICTION\n');
fprintf('==============================================\n\n');

% Default model type if nargin < 3 model_type = 'svm';
end

    % % 1. VALIDATE INPUTS fprintf('[1/5] Validating inputs...\n');

[ n_samples, n_features ] = size(features);
fprintf('   Samples:  %d\n', n_samples);
fprintf('   Features: %d\n', n_features);
fprintf('   Labels:   %d\n', length(labels));

% Check dimensions match if n_samples ~= length(labels)
    error('Number of samples (%d) must match number of labels (%d)',
          ... n_samples, length(labels));
end

    % Check class distribution unique_labels = unique(labels);
fprintf('\n   Class Distribution:\n');
    for
      i = 1 : length(unique_labels) count = sum(labels == unique_labels(i));
    fprintf('   - Class %d: %d samples (%.1f%%)\n', ... unique_labels(i), count,
            100 * count / n_samples);
    end

        % % 2. SPLIT DATA INTO TRAIN /
        TEST fprintf('\n[2/5] Splitting data (80%% train / 20%% test)...\n');

    % Stratified split to maintain class proportions rng(42);
    % For reproducibility cv = cvpartition(labels, 'HoldOut', 0.2);

    X_train = features(training(cv), :);
    y_train = labels(training(cv));
    X_test = features(test(cv), :);
    y_test = labels(test(cv));

    fprintf('   Training set:   %d samples\n', size(X_train, 1));
    fprintf('   Test set:       %d samples\n', size(X_test, 1));

    % %
        3. TRAIN MODEL fprintf('\n[3/5] Training %s classifier...\n',
                               upper(model_type));

    switch lower(model_type)
        case 'svm'
            % Support Vector Machine with RBF kernel
            model = fitcsvm(X_train, y_train, ...
                           'KernelFunction', 'rbf', ...
                           'Standardize', true, ...
                           'BoxConstraint', 1);
            fprintf('   ✓ SVM model trained (RBF kernel)\n');
            
        case 'randomforest'
            % Random Forest ensemble
            model = TreeBagger(100, X_train, y_train, ...
                              'Method', 'classification', ...
                              'OOBPrediction', 'on');
            fprintf('   ✓ Random Forest trained (100 trees)\n');
            
        case 'knn'
            % K-Nearest Neighbors
            model = fitcknn(X_train, y_train, ...
                           'NumNeighbors', 5, ...
                           'Standardize', true);
            fprintf('   ✓ KNN model trained (k=5)\n');
            
        otherwise
            error('Unknown model type: %s. Use svm, randomforest, or knn', model_type);
    end
    
    %% 4. MAKE PREDICTIONS
    fprintf('[4/5] Evaluating on test set...\n');
    
    % Predict
    if strcmp(model_type, 'randomforest')
        predictions_cell = predict(model, X_test);
        predictions = str2double(predictions_cell);
    else
        predictions = predict(model, X_test);
    end
    
    %% 5. COMPUTE METRICS
    fprintf('[5/5] Computing performance metrics...\n\n');
    
    % Accuracy
    accuracy = sum(predictions == y_test) / length(y_test);
    
    % Confusion matrix
    cm = confusionmat(y_test, predictions);
    
    % Compute precision, recall, F1 for each class
    num_classes = size(cm, 1);
    precision = zeros(num_classes, 1);
    recall = zeros(num_classes, 1);
    f1_score = zeros(num_classes, 1);
    
    for i = 1:
      num_classes TP = cm(i, i);
      FP = sum(cm( :, i)) - TP;
    FN = sum(cm(i, :)) - TP;

    precision(i) = TP / (TP + FP);
    recall(i) = TP / (TP + FN);
    f1_score(i) = 2 * (precision(i) * recall(i)) / (precision(i) + recall(i));
    end

        % Handle NaN(division by zero) precision(isnan(precision)) = 0;
    recall(isnan(recall)) = 0;
    f1_score(isnan(f1_score)) = 0;

    % Store metrics metrics.confusion_matrix = cm;
    metrics.precision = precision;
    metrics.recall = recall;
    metrics.f1_score = f1_score;
    metrics.accuracy = accuracy;

    % Return test data for further analysis
    test_labels = y_test;

    % %
        DISPLAY
            RESULTS fprintf('==============================================\n');
    fprintf('✓ MODEL TRAINING COMPLETE\n');
    fprintf('==============================================\n');
    fprintf('Model Type:       %s\n', upper(model_type));
    fprintf('Test Accuracy:    %.2f%%\n', accuracy * 100);
    fprintf('\n--- Per-Class Metrics ---\n');
    fprintf('Class\tPrecision\tRecall\t\tF1-Score\n');
    fprintf('-----\t---------\t------\t\t--------\n');
    for
      i = 1 : num_classes fprintf('%d\t%.4f\t\t%.4f\t\t%.4f\n',
                                  ... unique_labels(i), precision(i), recall(i),
                                  f1_score(i));
    end

        fprintf('\n--- Confusion Matrix ---\n');
    fprintf('          Predicted\n');
    fprintf('         ');
    for
      i = 1 : num_classes fprintf(' Class %d', unique_labels(i));
    end fprintf('\nActual\n');
    for
      i = 1 : num_classes fprintf('Class %d  ', unique_labels(i));
        for
          j = 1 : num_classes fprintf('%7d ', cm(i, j));
        end fprintf('\n');
        end

            % Performance
                  assessment fprintf('\n--- Performance Assessment ---\n');
        if accuracy
          >= 0.85 fprintf(
                 '🌟 EXCELLENT: Model shows strong predictive power\n');
        elseif accuracy >=
            0.70 fprintf('✓ GOOD: Model shows reasonable predictive power\n');
        elseif accuracy >= 0.60 fprintf('⚠ FAIR: Model needs improvement\n');
        else fprintf('❌ POOR: Consider different features or model\n');
        end

            fprintf('==============================================\n\n');
        end
