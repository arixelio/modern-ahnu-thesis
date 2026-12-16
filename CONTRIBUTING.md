# Contributing

Keep changes focused and document configuration changes alongside the implementation.
Preset defaults belong in `presets/`; manuscript-specific overrides belong in
`config.typ`. Record the source, version, and scope of institutional requirements
in `docs/` before presenting a setting as a submission requirement.

## Language and documentation

Use English for project-facing documentation outside `docs/`, code comments,
diagnostics, package descriptions, and descriptive preset notes. Chinese is allowed
in `docs/` and in manuscript text, metadata, data, and labels rendered in the PDF.
Use English comments in documentation code examples as well.

Describe supported behavior, configuration, and limitations directly. Do not include
conversation transcripts, workstation-specific observations, or task execution logs.
Keep source records distinct from current requirements and implementation details.

## Validation

Run `python3 scripts/build.py` to build the current configuration. For changes to
shared thesis layout, run `python3 scripts/verify.py` with Typst and Poppler available.
For journal changes, build both `journal` and `journal-lite`, inspect compiler
diagnostics, and review the rendered pages. See [docs/validation.md](docs/validation.md).

Keep generated PDFs in `build/` and temporary files under `/tmp/codex-modern-ahnu-thesis-*`.
Font files are excluded from Git. Supply full fonts through the documented local
font directory or CI secret, subject to their licenses.
