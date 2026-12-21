# MatDoc

[![MATLAB R2019b+](https://img.shields.io/badge/MATLAB-R2019b%2B-orange.svg)](https://www.mathworks.com/products/matlab.html)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/YOUR_GITHUB_USERNAME/MatDoc/actions/workflows/ci.yml/badge.svg)](https://github.com/YOUR_GITHUB_USERNAME/MatDoc/actions/workflows/ci.yml)
[![View MatDoc on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/FILE_EXCHANGE_ID)

**Generate clean API documentation straight from the help text of your MATLAB code.**

MatDoc scans a folder of `.m` files, extracts each signature and help block
(without running any code) and writes a single, linked API reference in
**Markdown** (ideal for GitHub) or **HTML**. No toolboxes, no configuration.

![MatDoc cover](images/cover.png)

## Features

- Zero configuration: point it at a folder and get documentation.
- Works with functions, classes (class-level help) and scripts.
- Understands the standard MATLAB help layout: H1 line, description,
  `Inputs:` / `Outputs:` / `Example:` sections and `See also` links.
- Cross-links functions that reference each other in `See also`.
- Markdown or self-contained HTML (light and dark mode, no external assets).
- Pure static analysis: your code is never executed.
- Pure MATLAB, R2019b or newer, no toolbox dependencies.

## Installation

**From GitHub / File Exchange:** download the repository (or the latest
release) and add the `toolbox` folder to the MATLAB path:

```matlab
addpath("path/to/MatDoc/toolbox")
savepath   % optional
```

**As a toolbox installer:** run `tools/buildToolbox` (R2023a+) to create
`release/MatDoc-1.0.0.mltbx`, then double-click the file to install it.

## Quick start

```matlab
% Markdown reference for every .m file in "src"
matdoc("src");

% HTML reference, including sub-folders, in a custom location
matdoc("src", 'Format', 'html', 'Recursive', true, 'OutputFolder', 'docs/api');
```

Try it on the bundled samples:

```matlab
matdoc("examples/sample", 'OutputFolder', "docs");
```

## Writing documentation MatDoc understands

```matlab
function total = addNumbers(a, b)
%ADDNUMBERS Add two numbers together.
%   TOTAL = ADDNUMBERS(A, B) returns the sum of A and B.
%
%   Inputs:
%       a - First addend
%       b - Second addend
%
%   Example:
%       s = addNumbers(2, 3)   % returns 5
%
%   See also scaleVector, plus.
```

| Element | Meaning |
|---------|---------|
| First help line | Summary shown in the table of contents |
| Text before the first heading | Description |
| `Title:` on its own line | Starts a named section (`Inputs:`, `Outputs:`, `Example:`, `Notes:` ...) |
| `See also a, b` | Rendered as links when the target is documented too |

## Function reference

| Function | Description |
|----------|-------------|
| `matdoc(folder, Name, Value)` | Generate the API reference; returns the output file path |
| `matdocParse(file)` | Parse one file and return a struct (signature, help, sections) |
| `matdocVersion()` | Installed version |

### `matdoc` options

| Name | Default | Description |
|------|---------|-------------|
| `OutputFolder` | `"docs"` | Destination folder (created if needed) |
| `Format` | `"markdown"` | `"markdown"` or `"html"` |
| `Title` | `"<folder> API Reference"` | Page title |
| `Recursive` | `false` | Scan sub-folders |
| `IncludePrivate` | `false` | Document files inside `private` folders |

## Limitations (v1.0.0)

- Output is a single page; one page per function is planned.
- Class methods and `+package` namespaces are not documented individually yet.
- Help text placed after a block comment (`%{ ... %}`) at the top of a file is not detected.

## Testing

```matlab
runtests("tests")
```

## Contributing

Issues and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 Radwan Almsora.
