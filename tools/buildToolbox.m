function buildToolbox()
%BUILDTOOLBOX Package MatDoc as a MATLAB toolbox installer (.mltbx).
%   Requires MATLAB R2023a or newer. The installer is written to the
%   "release" folder.

rootDir = fileparts(fileparts(mfilename('fullpath')));
opts = matlab.addons.toolbox.ToolboxOptions(fullfile(rootDir, 'toolbox'), "a2ebc4b6-1c75-4707-b2b6-546e0847e5bf");
opts.ToolboxName = "MatDoc";
opts.ToolboxVersion = "1.0.0";
opts.Summary = "Generate Markdown or HTML API documentation from MATLAB help text.";
opts.Description = "MatDoc scans MATLAB files, extracts signatures and help comments, and writes a single linked API reference in Markdown or HTML. No code is executed.";
opts.AuthorName = "Radwan Almsora";
opts.MinimumMatlabRelease = "R2019b";
opts.ToolboxImageFile = fullfile(rootDir, 'images', 'cover.png');
if ~isfolder(fullfile(rootDir, 'release'))
    mkdir(fullfile(rootDir, 'release'));
end
opts.OutputFile = fullfile(rootDir, 'release', 'MatDoc-1.0.0.mltbx');
matlab.addons.toolbox.packageToolbox(opts);
fprintf('Created %s\n', opts.OutputFile);
end
