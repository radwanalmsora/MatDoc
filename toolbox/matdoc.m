function outputFile = matdoc(sourceFolder, options)
%MATDOC Generate API documentation from the help text of MATLAB files.
%   MATDOC(SOURCEFOLDER) scans every .m file in SOURCEFOLDER, extracts the
%   function signature and the help comment block, and writes a single,
%   self-contained API reference to the folder "docs" of the current
%   directory. No code is executed.
%
%   OUTPUTFILE = MATDOC(SOURCEFOLDER, Name, Value) customizes the output
%   and returns the path of the generated file.
%
%   Name-Value Arguments:
%       OutputFolder   - Destination folder (default "docs").
%       Format         - "markdown" (default) or "html".
%       Title          - Page title (default "<folder name> API Reference").
%       Recursive      - Also scan sub-folders (default false).
%       IncludePrivate - Also document files inside "private" folders
%                        (default false).
%
%   Help conventions understood by MATDOC:
%       The first help line (H1) becomes the summary. A line that contains
%       only a capitalized title followed by a colon, such as "Inputs:" or
%       "Example:", starts a new section. A "See also" line is turned into
%       links between the documented files.
%
%   Example:
%       % Build a Markdown reference for the "src" folder
%       matdoc("src");
%
%       % Build an HTML reference, including sub-folders
%       matdoc("src", 'Format', 'html', 'Recursive', true, ...
%           'OutputFolder', 'docs/api');
%
%   See also matdocParse, matdocVersion.

arguments
    sourceFolder (1,1) string {mustBeFolder}
    options.OutputFolder (1,1) string = "docs"
    options.Format (1,1) string = "markdown"
    options.Title (1,1) string = ""
    options.Recursive (1,1) logical = false
    options.IncludePrivate (1,1) logical = false
end

fmt = lower(options.Format);
if ~ismember(fmt, ["markdown", "html"])
    error('matdoc:invalidFormat', ...
        'Format must be "markdown" or "html" (got "%s").', options.Format);
end

files = listSourceFiles(sourceFolder, options.Recursive, options.IncludePrivate);
if isempty(files)
    error('matdoc:noSourceFiles', 'No .m files found in "%s".', sourceFolder);
end

infos = cell(numel(files), 1);
for k = 1:numel(files)
    infos{k} = matdocParse(files(k));
end
infos = [infos{:}];
[~, order] = sort(lower(string({infos.Name})));
infos = infos(order);

titleText = options.Title;
if titleText == ""
    w = what(char(sourceFolder));
    if isempty(w)
        absFolder = char(sourceFolder);
    else
        absFolder = w(1).path;
    end
    [~, folderName] = fileparts(absFolder);
    titleText = string(folderName) + " API Reference";
end

if fmt == "markdown"
    content = renderMarkdown(infos, titleText);
    ext = ".md";
else
    content = renderHtml(infos, titleText);
    ext = ".html";
end

outFolder = char(options.OutputFolder);
if ~isfolder(outFolder)
    mkdir(outFolder);
end
outputFile = string(fullfile(outFolder, "index" + ext));

fid = fopen(outputFile, 'w', 'n', 'UTF-8');
if fid < 0
    error('matdoc:cannotWrite', 'Could not open "%s" for writing.', outputFile);
end
closer = onCleanup(@() fclose(fid));
fprintf(fid, '%s', char(content));
clear closer

if nargout == 0
    fprintf('matdoc: documented %d file(s) -> %s\n', numel(infos), outputFile);
end
end
