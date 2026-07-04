function [model, results] = train_wesad_model(featureTable, cfg)
%TRAIN_WESAD_MODEL Train and evaluate a supervised classifier.

rng(cfg.randomSeed);

predictorTable = removevars(featureTable, ["Subject", "StartSecond", "EndSecond", "Label", "LabelId"]);
response = featureTable.Label;

validRows = all(isfinite(predictorTable{:,:}), 2);
predictorTable = predictorTable(validRows, :);
response = response(validRows);

partition = cvpartition(response, "Holdout", cfg.holdoutFraction);
trainIdx = training(partition);
testIdx = test(partition);

try
    template = templateSVM("KernelFunction", "linear", "Standardize", true);
    model = fitcecoc(predictorTable(trainIdx, :), response(trainIdx), "Learners", template);
catch
    warning("fitcecoc was unavailable. Falling back to a decision tree.");
    model = fitctree(predictorTable(trainIdx, :), response(trainIdx));
end

predicted = predict(model, predictorTable(testIdx, :));
truth = response(testIdx);

accuracy = mean(predicted == truth);
labels = categories(response);

results.metrics = table(accuracy, sum(trainIdx), sum(testIdx), ...
    'VariableNames', {'Accuracy', 'TrainWindows', 'TestWindows'});
results.confusionMatrix = array2table(confusionmat(truth, predicted, 'Order', categorical(labels)), ...
    'VariableNames', cellstr(matlab.lang.makeValidName("Pred_" + labels)), ...
    'RowNames', cellstr("True_" + labels));
results.predicted = predicted;
results.truth = truth;
end
