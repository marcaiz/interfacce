function convert_wesad_pickles(cfg)
%CONVERT_WESAD_PICKLES Convert missing WESAD .pkl files to .mat files.

subjects = list_wesad_subjects(cfg.projectRoot);
missingMat = strings(0);

for i = 1:numel(subjects)
    subject = subjects(i);
    matPath = fullfile(cfg.projectRoot, subject, subject + ".mat");
    pklPath = fullfile(cfg.projectRoot, subject, subject + ".pkl");

    if isfile(pklPath) && ~isfile(matPath)
        missingMat(end + 1) = subject; %#ok<AGROW>
    end
end

if isempty(missingMat)
    return;
end

fprintf("MAT files missing for %d subject(s). Trying Python conversion...\n", numel(missingMat));

commands = [
    sprintf('python "%s" --base "%s"', cfg.pythonConverter, cfg.projectRoot)
    sprintf('python3 "%s" --base "%s"', cfg.pythonConverter, cfg.projectRoot)
    sprintf('py "%s" --base "%s"', cfg.pythonConverter, cfg.projectRoot)
];

status = 1;
output = "";
for i = 1:numel(commands)
    [status, output] = system(commands(i));
    if status == 0
        break;
    end
end

if status ~= 0
    warning("Automatic conversion failed. Run this manually from the project folder: python3 tools/convert_wesad_pickles.py --base .");
end

disp(output);
end
