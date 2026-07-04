clear; clc;

addpath(fullfile(pwd, "src"));

cfg = wesad_config(pwd);

if cfg.autoConvertMissingMat
    convert_wesad_pickles(cfg);
end

features = build_wesad_feature_table(cfg);

if isempty(features)
    error("No feature rows were created. Check that WESAD .mat files exist in the subject folders.");
end

[model, results] = train_wesad_model(features, cfg);

disp(results.metrics);
disp(results.confusionMatrix);

if ~exist(cfg.outputDir, "dir")
    mkdir(cfg.outputDir);
end

save(fullfile(cfg.outputDir, "wesad_model.mat"), "model", "results", "cfg");
writetable(features, fullfile(cfg.outputDir, "wesad_features.csv"));

fprintf("Done. Model and features saved in: %s\n", cfg.outputDir);
