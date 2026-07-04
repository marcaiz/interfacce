function subjects = list_wesad_subjects(projectRoot)
%LIST_WESAD_SUBJECTS Return subject folders such as S2, S3, ...

entries = dir(fullfile(projectRoot, "S*"));
names = string({entries([entries.isdir]).name});

isSubject = false(size(names));
for i = 1:numel(names)
    isSubject(i) = ~isempty(regexp(names(i), "^S\d+$", "once"));
end

subjects = sort_nat(names(isSubject));
end

function values = sort_nat(values)
numbers = zeros(size(values));
for i = 1:numel(values)
    token = regexp(values(i), "\d+", "match", "once");
    numbers(i) = str2double(token);
end
[~, order] = sort(numbers);
values = values(order);
end
