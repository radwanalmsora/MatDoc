# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-21

### Added
- `matdoc`: generate a single linked API reference (Markdown or HTML) from the
  help text of all `.m` files in a folder, with optional recursion.
- `matdocParse`: static parser returning signature, inputs, outputs, summary,
  description, named sections and "See also" links for one file.
- `matdocVersion`: returns the installed toolbox version.
- Support for functions, classes (class-level help) and scripts.
- Unit tests, sample files, GitHub Actions workflow and toolbox packaging script.
