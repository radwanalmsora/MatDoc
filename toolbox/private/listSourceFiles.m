function files = listSourceFiles(folder, recursive, includePrivate)
%LISTSOURCEFILES List the .m files to document (column string array).

if recursive
    d = dir(fullfile(char(folder), '**', '*.m'));
else
    d = dir(fullfile(char(folder), '*.m'));
end
d = d(~[d.isdir]);
if isempty(d)
    files = strings(0, 1);
    return
end

files = string(fullfile({d.folder}, {d.name}))';
files = files(~endsWith(files, filesep + "Contents.m"));
if ~includePrivate
    files = files(~contains(files, filesep + "private" + filesep));
end
files = sort(files);
end
