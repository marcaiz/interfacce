clear; clc; close all;

addpath(fullfile(pwd, "src"));

cfg = wesad_config(pwd);
cfg.windowSeconds = 20;
cfg.stepSeconds = 10;
cfg.holdoutFraction = 0.30;

subjectData = create_demo_subject(cfg);
features = extract_chest_features(subjectData, cfg);
[~, results] = train_wesad_model(features, cfg);

fig = figure( ...
    "Name", "Simulazione WESAD - Stress Classification", ...
    "NumberTitle", "off", ...
    "Color", "white", ...
    "Position", [120 120 1100 680]);

tiledlayout(fig, 2, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
seconds = (0:numel(subjectData.labels)-1) / cfg.chestFs;
plot(seconds, subjectData.chest.EDA, "LineWidth", 1);
hold on;
plot(seconds, subjectData.chest.Resp, "LineWidth", 1);
grid on;
xlabel("Tempo (s)");
ylabel("Ampiezza simulata");
title("Segnali fisiologici simulati");
legend(["EDA", "Resp"], "Location", "best");

nexttile;
labelNames = string(subjectData.labels);
labelNames(labelNames == "1") = "baseline";
labelNames(labelNames == "2") = "stress";
labelNames(labelNames == "3") = "amusement";
plot(seconds, double(categorical(labelNames)), "LineWidth", 1.5);
grid on;
xlabel("Tempo (s)");
ylabel("Classe");
title("Etichette WESAD simulate");
yticks(1:3);
yticklabels(categories(categorical(labelNames)));

nexttile;
if exist("confusionchart", "file") == 2
    confusionchart(results.truth, results.predicted);
    title("Matrice di confusione");
else
    imagesc(table2array(results.confusionMatrix));
    axis equal tight;
    colorbar;
    title("Matrice di confusione");
    xticks(1:width(results.confusionMatrix));
    yticks(1:height(results.confusionMatrix));
    xticklabels(results.confusionMatrix.Properties.VariableNames);
    yticklabels(results.confusionMatrix.Properties.RowNames);
end

nexttile;
bar(results.metrics.Accuracy);
ylim([0 1]);
grid on;
xticks(1);
xticklabels("Accuracy");
ylabel("Score");
title(sprintf("Accuracy: %.2f%%", results.metrics.Accuracy * 100));

disp("Simulazione completata.");
disp(results.metrics);
disp(results.confusionMatrix);

function subjectData = create_demo_subject(cfg)
fs = cfg.chestFs;
segmentSeconds = 180;
samplesPerSegment = segmentSeconds * fs;
labels = [
    ones(samplesPerSegment, 1);
    2 * ones(samplesPerSegment, 1);
    3 * ones(samplesPerSegment, 1)
];

n = numel(labels);
t = (0:n-1)' / fs;
rng(cfg.randomSeed);

stressMask = labels == 2;
amusementMask = labels == 3;

eda = 0.7 + 0.05 * randn(n, 1) + 0.65 * stressMask + 0.20 * amusementMask;
resp = sin(2 * pi * 0.22 * t) + 0.12 * randn(n, 1) + 0.35 * sin(2 * pi * 0.35 * t) .* stressMask;
ecg = sin(2 * pi * 1.15 * t) + 0.08 * randn(n, 1) + 0.20 * sin(2 * pi * 1.55 * t) .* stressMask;
emg = 0.15 * randn(n, 1) + 0.35 * randn(n, 1) .* stressMask;
temp = 32.8 + 0.05 * randn(n, 1) - 0.35 * stressMask + 0.10 * amusementMask;
acc = [
    0.02 * randn(n, 1) + 0.12 * amusementMask, ...
    0.02 * randn(n, 1) + 0.08 * stressMask, ...
    1.00 + 0.02 * randn(n, 1)
];

subjectData.subject = "DEMO";
subjectData.labels = labels;
subjectData.chest.ACC = acc;
subjectData.chest.ECG = ecg;
subjectData.chest.EMG = emg;
subjectData.chest.EDA = eda;
subjectData.chest.Temp = temp;
subjectData.chest.Resp = resp;
end
