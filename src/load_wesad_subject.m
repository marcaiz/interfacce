function subjectData = load_wesad_subject(subjectId, cfg)
%LOAD_WESAD_SUBJECT Load one WESAD subject from the converted .mat file.

matPath = fullfile(cfg.projectRoot, subjectId, subjectId + ".mat");

if ~isfile(matPath)
    error("Missing %s. Convert the subject .pkl file first.", matPath);
end

loaded = load(matPath);

if ~isfield(loaded, "data")
    error("File %s does not contain a variable named data.", matPath);
end

data = loaded.data;

subjectData.subject = subjectId;
subjectData.labels = double(data.label(:));
subjectData.chest = data.signal.chest;
end
