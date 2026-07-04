function cfg = wesad_config(projectRoot)
%WESAD_CONFIG Central settings for the WESAD MATLAB pipeline.

if nargin < 1
    projectRoot = pwd;
end

cfg.projectRoot = projectRoot;
cfg.outputDir = fullfile(projectRoot, "output");
cfg.pythonConverter = fullfile(projectRoot, "tools", "convert_wesad_pickles.py");

cfg.autoConvertMissingMat = true;

cfg.chestFs = 700;
cfg.windowSeconds = 60;
cfg.stepSeconds = 30;
cfg.minLabelAgreement = 0.80;

cfg.keepLabels = [1 2 3];
cfg.labelNames = containers.Map( ...
    {1, 2, 3}, ...
    {"baseline", "stress", "amusement"} ...
);

cfg.chestSignals = ["ACC", "ECG", "EMG", "EDA", "Temp", "Resp"];
cfg.randomSeed = 42;
cfg.holdoutFraction = 0.25;
end
