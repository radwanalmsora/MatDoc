function info = matdocParse(filePath)
%MATDOCPARSE Parse the signature and help text of a MATLAB file.
%   INFO = MATDOCPARSE(FILEPATH) reads the .m file FILEPATH and returns a
%   scalar struct that describes the file. The file is never executed.
%
%   Fields of INFO:
%       Name        - File name without extension
%       File        - Path of the parsed file
%       Type        - "function", "class" or "script"
%       Signature   - Normalized declaration, for example "y = f(x)"
%       Inputs      - Input argument names (1xN string)
%       Outputs     - Output argument names (1xN string)
%       HasHelp     - True when a help comment block was found
%       Summary     - First help line (the H1 line) without the file name
%       Description - Help text located before the first section heading
%       Sections    - Struct array (Title, Body) of named help sections
%       SeeAlso     - Names listed in the "See also" line (1xN string)
%
%   Example:
%       info = matdocParse("myFunction.m");
%       disp(info.Summary)
%
%   See also matdoc, matdocVersion.

arguments
    filePath (1,1) string {mustBeFile}
end

[~, name] = fileparts(char(filePath));
name = char(name);
lines = splitlines(string(fileread(filePath)));
n = numel(lines);

info = struct( ...
    'Name', string(name), ...
    'File', filePath, ...
    'Type', "script", ...
    'Signature', "", ...
    'Inputs', strings(1, 0), ...
    'Outputs', strings(1, 0), ...
    'HasHelp', false, ...
    'Summary', "", ...
    'Description', "", ...
    'Sections', struct('Title', {}, 'Body', {}), ...
    'SeeAlso', strings(1, 0));

% ---- Locate the declaration (function / classdef) ------------------------
declStart = 0;
inBlock = false;
for k = 1:n
    t = strtrim(lines(k));
    if inBlock
        inBlock = t ~= "%}";
        continue
    end
    if t == "%{"
        inBlock = true;
        continue
    end
    if t == "" || startsWith(t, "%")
        continue
    end
    if ~isempty(regexp(t, '^function(\s|\[)', 'once'))
        info.Type = "function";
        declStart = k;
    elseif ~isempty(regexp(t, '^classdef(\s|\()', 'once'))
        info.Type = "class";
        declStart = k;
    end
    break
end

declEnd = 0;
if declStart > 0
    declEnd = declStart;
    sigText = strtrim(lines(declStart));
    while endsWith(sigText, "...") && declEnd < n
        declEnd = declEnd + 1;
        sigText = strtrim(extractBefore(sigText, strlength(sigText) - 2)) ...
            + " " + strtrim(lines(declEnd));
    end
    sigText = regexprep(sigText, '\s*%.*$', '');
    sigText = regexprep(sigText, ';\s*$', '');
    info = parseDeclaration(info, sigText);
end

% ---- Extract the help comment block --------------------------------------
if declEnd > 0
    helpLines = commentBlock(lines, nextNonBlank(lines, declEnd + 1));
    if isempty(helpLines)
        % Some authors place the help text above the declaration.
        helpLines = commentBlock(lines, nextNonBlank(lines, 1));
    end
else
    helpLines = commentBlock(lines, nextNonBlank(lines, 1));
end

if isempty(helpLines)
    return
end

info.HasHelp = true;

% ---- H1 line --------------------------------------------------------------
h1 = strtrim(helpLines(1));
h1 = regexprep(h1, ['^' name '\s*[-:]?\s+'], '', 'ignorecase');
info.Summary = h1;

% ---- Description, sections and "See also" --------------------------------
body = helpLines(2:end);
secTitles = strings(0, 1);
secBodies = {};
descLines = strings(0, 1);
seeAlso = strings(1, 0);
cur = 0;

for k = 1:numel(body)
    line = body(k);

    seeTok = regexp(char(line), '^\s*see\s+also:?\s*(.*)$', 'tokens', 'once', 'ignorecase');
    if ~isempty(seeTok)
        names = string(regexp(seeTok{1}, '[\w\.]+', 'match'));
        names = regexprep(names, '\.+$', '');
        names = names(names ~= "" & lower(names) ~= "and");
        seeAlso = [seeAlso, reshape(names, 1, [])]; %#ok<AGROW>
        continue
    end

    headTok = regexp(char(line), '^\s{0,4}([A-Z][A-Za-z\- ]{1,30}):\s*$', 'tokens', 'once');
    if ~isempty(headTok)
        secTitles(end + 1, 1) = string(headTok{1}); %#ok<AGROW>
        secBodies{end + 1, 1} = strings(0, 1); %#ok<AGROW>
        cur = numel(secTitles);
    elseif cur == 0
        descLines(end + 1, 1) = line; %#ok<AGROW>
    else
        secBodies{cur} = [secBodies{cur}; line];
    end
end

info.Description = cleanBlock(descLines);
for q = 1:numel(secTitles)
    info.Sections(q).Title = secTitles(q);
    info.Sections(q).Body = cleanBlock(secBodies{q});
end
if ~isempty(seeAlso)
    info.SeeAlso = reshape(unique(seeAlso, 'stable'), 1, []);
end
end

% =========================================================================
function info = parseDeclaration(info, sigText)
%PARSEDECLARATION Fill Signature, Inputs and Outputs from a declaration line.

if info.Type == "class"
    info.Signature = sigText;
    return
end

rest = strtrim(regexprep(char(sigText), '^function\s*', ''));
iPar = find(rest == '(', 1);
if isempty(iPar)
    head = rest;
    argStr = '';
else
    head = rest(1:iPar - 1);
    argStr = rest(iPar + 1:end);
    iClose = find(argStr == ')', 1, 'last');
    if ~isempty(iClose)
        argStr = argStr(1:iClose - 1);
    end
end
iEq = find(head == '=', 1);
if isempty(iEq)
    outPart = '';
    fname = strtrim(head);
else
    outPart = head(1:iEq - 1);
    fname = strtrim(head(iEq + 1:end));
end

outs = string(regexp(regexprep(outPart, '[\[\]]', ''), '[^\s,]+', 'match'));
ins = strtrim(split(string(argStr), ","));
ins = ins(strlength(ins) > 0);

info.Outputs = reshape(outs, 1, []);
info.Inputs = reshape(ins, 1, []);

sig = string(fname) + "(" + strjoin(info.Inputs, ", ") + ")";
if numel(outs) == 1
    sig = outs + " = " + sig;
elseif numel(outs) > 1
    sig = "[" + strjoin(outs, ", ") + "] = " + sig;
end
info.Signature = sig;
end

% =========================================================================
function idx = nextNonBlank(lines, idx)
n = numel(lines);
while idx <= n && strtrim(lines(idx)) == ""
    idx = idx + 1;
end
end

% =========================================================================
function out = commentBlock(lines, idx)
%COMMENTBLOCK Return consecutive comment lines (without the % prefix).
out = strings(0, 1);
n = numel(lines);
if idx < 1 || idx > n
    return
end
while idx <= n
    t = strtrim(lines(idx));
    if ~startsWith(t, "%") || startsWith(t, "%{") || startsWith(t, "%}")
        break
    end
    out(end + 1, 1) = regexprep(lines(idx), '^\s*%+ ?', ''); %#ok<AGROW>
    idx = idx + 1;
end
end

% =========================================================================
function s = cleanBlock(lines)
%CLEANBLOCK Trim blank edges, remove common indentation, join with newlines.
if isempty(lines)
    s = "";
    return
end
lines = reshape(lines, [], 1);
nonBlank = find(strtrim(lines) ~= "");
if isempty(nonBlank)
    s = "";
    return
end
lines = lines(nonBlank(1):nonBlank(end));
isBlank = strtrim(lines) == "";
indent = strlength(lines) - strlength(regexprep(lines, '^\s+', ''));
m = min(indent(~isBlank));
if m > 0
    lines = extractAfter(lines, m);
    lines(ismissing(lines)) = "";
end
s = strjoin(lines, newline);
end
