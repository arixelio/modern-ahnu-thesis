<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Writing your thesis

Start with `config.typ`, then edit the files below. The chapter arrangement is a
suggestion, not a university requirement. Rename, add, or remove chapters to fit
your discipline. No research results are supplied by this template.

| File in `content/` | Purpose |
| --- | --- |
| `abstracts.typ` | Chinese and English abstracts and keywords |
| `body.typ` | Chapter order; add or remove `#include` statements here |
| `01-introduction.typ` | Background, questions, headings, emphasis, lists, and footnotes |
| `02-related-work.typ` | Literature review and citation syntax |
| `03-methods.typ` | Research design, equations, ordered lists, and code blocks |
| `04-results.typ` | Figures, CSV data, three-line tables, and cross-references |
| `05-discussion.typ` | Interpretation and limitations |
| `06-conclusion.typ` | Conclusions and future work |
| `acknowledgements.typ` | Acknowledgements; automatically omitted in master review mode |
| `symbols.typ` | Symbols actually used in your manuscript |
| `appendices.typ` | Supplementary material with independent numbering |
| `summary.typ` | Master-only B5 extended abstract, separate from the ordinary abstract |

`main.typ` assembles the front and back matter and includes `body.typ`.
Covers, the contents, page numbering, and master lists of figures and tables are
generated automatically. Do not type their page numbers yourself.

## Common edits

- **New chapter:** create a `.typ` file with an `= Chapter title`, then add its `#include` to `body.typ`.
- **Section:** use `== Section title`; use `=== Subsection title` for the next level.
- **Cross-reference:** attach `<my-label>` to a heading, figure, or equation, then reference it with `@my-label`.
- **Images and data:** paths are relative to the file using them. From a chapter, `../data/example.svg` points to `data/example.svg`.
- **References:** replace the fictional entries in `references.bib` and update the `@citation-key` references in the chapters.
- **Appendix:** add another `#appendix[Title][Content]` call in `appendices.typ` for the next letter.
- **Declaration:** obtain the official text and pass `declaration: [...]` to the `dissertation(...)` call in `main.typ`; the current placeholder is not an official declaration.
- **Unused material:** remove its argument from `main.typ` or clear the corresponding content. A heading in a chapter remains visible even when its body is empty.

The CSV values, flowchart, formulas, and bibliography demonstrate syntax only.
Replace them with your work. Complete the ordinary and extended abstracts after
your results are final; the starter does not satisfy thesis length requirements.

## Maintaining the template

Use `template/dissertation.typ` for dissertations and `template/journal.typ` for journal articles.
Shared manuscript helpers (`appendix`, `three-line-table`, `unnumbered`) live in
`template/common.typ`; the dissertation entrypoint also exports them. The journal
entrypoint exports `journal-figure` and `three-line-table`.

| Module in `template/` | Responsibility |
| --- | --- |
| `dissertation.typ` | Bachelor/master assembly, dissertation and summary interfaces |
| `journal.typ` | Article assembly, columns and English abstract placement |
| `components/dissertation/` | Covers, forms, front matter, body styles, headers, numbering and summary |
| `components/journal/` | Authors, headers, front matter, back matter and figures |
| `common.typ` | Shared fonts, document styles, fixed lines and writing helpers |
| `presets.typ` | JSON validation, category IDs, inheritance and layout decoding |
| `config.typ` | Configuration resolution and compiler input overrides |
| `metadata.typ` | Internal optional defaults and required fields for active features |

Presets are data under `presets/dissertation/` and `presets/journal/`.
Keep only the active manuscript's metadata in root `config.typ`; see
[configuration](configuration.md), [dissertations](dissertation/README.md), and
[journal articles](journal/README.md) for separate examples.

Run `python3 scripts/verify.py` after changing templates or configuration. It builds
both document types in temporary project copies and checks layout, numbering,
privacy, spacing, required metadata and legacy preset aliases.
