function featureTable = extract_chest_features(subjectData, cfg)
%EXTRACT_CHEST_FEATURES Extract statistical features from chest signals.

fs = cfg.chestFs;
windowSamples = cfg.windowSeconds * fs;
stepSamples = cfg.stepSeconds * fs;
labels = subjectData.labels;
nSamples = numel(labels);

rows = {};
rowIndex = 0;

for startIdx = 1:stepSamples:(nSamples - windowSamples + 1)
    stopIdx = startIdx + windowSamples - 1;
    labelWindow = labels(startIdx:stopIdx);
    kept = ismember(labelWindow, cfg.keepLabels);

    if mean(kept) < cfg.minLabelAgreement
        continue;
    end

    keptLabels = labelWindow(kept);
    majorityLabel = mode(keptLabels);
    agreement = mean(labelWindow == majorityLabel);

    if agreement < cfg.minLabelAgreement
        continue;
    end

    rowIndex = rowIndex + 1;
    row = table();
    row.Subject = categorical(string(subjectData.subject));
    row.StartSecond = (startIdx - 1) / fs;
    row.EndSecond = stopIdx / fs;
    row.Label = categorical(string(cfg.labelNames(majorityLabel)));
    row.LabelId = majorityLabel;

    for signalName = cfg.chestSignals
        fieldName = char(signalName);

        if ~isfield(subjectData.chest, fieldName)
            continue;
        end

        signal = double(subjectData.chest.(fieldName));
        signalWindow = align_signal_window(signal, startIdx, stopIdx, nSamples);
        row = [row signal_features(signalWindow, signalName)]; %#ok<AGROW>
    end

    rows{rowIndex} = row; %#ok<AGROW>
end

if isempty(rows)
    featureTable = table();
else
    featureTable = vertcat(rows{:});
end
end

function window = align_signal_window(signal, startIdx, stopIdx, labelSamples)
if isvector(signal)
    signal = signal(:);
end

if size(signal, 1) == labelSamples
    window = signal(startIdx:stopIdx, :);
else
    signalStart = max(1, round((startIdx - 1) / labelSamples * size(signal, 1)) + 1);
    signalStop = min(size(signal, 1), round(stopIdx / labelSamples * size(signal, 1)));
    window = signal(signalStart:signalStop, :);
end
end

function features = signal_features(window, signalName)
if isempty(window)
    features = table();
    return;
end

if size(window, 2) == 1
    features = one_channel_features(window, signalName);
else
    channelTables = cell(1, size(window, 2));
    for channel = 1:size(window, 2)
        channelName = signalName + "_" + string(channel);
        channelTables{channel} = one_channel_features(window(:, channel), channelName);
    end
    features = horzcat(channelTables{:});
end
end

function features = one_channel_features(x, prefix)
x = x(:);
x = x(isfinite(x));

if isempty(x)
    values = nan(1, 10);
else
    centered = x - mean(x);
    values = [ ...
        mean(x), ...
        std(x), ...
        median(x), ...
        min(x), ...
        max(x), ...
        range(x), ...
        sqrt(mean(x .^ 2)), ...
        iqr_fallback(x), ...
        mean(abs(centered)), ...
        zero_crossing_rate(centered) ...
    ];
end

names = prefix + "_" + ["mean", "std", "median", "min", "max", "range", "rms", "iqr", "mad", "zcr"];
features = array2table(values, 'VariableNames', cellstr(matlab.lang.makeValidName(names)));
end

function value = iqr_fallback(x)
q = prctile(x, [25 75]);
value = q(2) - q(1);
end

function value = zero_crossing_rate(x)
if numel(x) < 2
    value = 0;
else
    value = mean(diff(sign(x)) ~= 0);
end
end
