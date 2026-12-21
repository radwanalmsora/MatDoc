# File Exchange listing: MatDoc

Copy these values into the File Exchange submission form
(or let the GitHub link import the README automatically).

**Title**
MatDoc: API Documentation Generator for MATLAB

**Summary** (one line)
Generate linked Markdown or HTML API documentation from the help text of your MATLAB functions, classes and scripts.

**Description**
MatDoc turns the help comments you already write into a clean, linked API reference. Point it at a folder and it extracts every signature, summary, description, Inputs/Outputs/Example section and "See also" link, then writes one Markdown page (perfect for GitHub) or one self-contained HTML page (light and dark mode).

Key points:
- No configuration and no toolbox dependencies (R2019b or newer)
- Static analysis only: your code is never executed
- Cross-links functions that reference each other in "See also"
- Optional recursion into sub-folders; private folders excluded by default
- Includes unit tests, sample files and a script to build a .mltbx installer

Quick start:
    addpath("MatDoc/toolbox")
    matdoc("src")                          % Markdown -> docs/index.md
    matdoc("src", 'Format', 'html')        % HTML     -> docs/index.html

**Version**
1.0.0 (initial release)

**MATLAB Release Compatibility**
Created with R2023a. Compatible with R2019b and later releases.
Platform compatibility: Windows, macOS, Linux.

**Required Products**
None (MATLAB only).

**Tags**
documentation, help, api reference, markdown, html, docs generator, code documentation, developer tools, utilities, github

**License**
MIT

**Cover image**
images/cover.png
