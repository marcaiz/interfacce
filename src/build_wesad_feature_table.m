function featureTable = build_wesad_feature_table(cfg)
%BUILD_WESAD_FEATURE_TABLE Create one feature row per valid time window.

subjects = list_wesad_subjects(cfg.projectRoot);
tables = cell(0);

for i = 1:numel(subjects)
    subject = subjects(i);
    matPath = fullfile(cfg.projectRoot, subject, subject + ".mat");

    if ~isfile(matPath)
        fprintf("Skipping %s: no .mat file found.\n", subject);
        continue;
    end

    fprintf("Processing %s...\n", subject);
    subjectData = load_wesad_subject(subject, cfg);
    tables{end + 1} = extract_chest_features(subjectData, cfg); %#ok<AGROW>
end

if isempty(tables)
    featureTable = table();
else
    featureTable = vertcat(tables{:});
end
end
