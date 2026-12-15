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
- **Declaration:** obtain the official text and pass `declaration: [...]` to the `thesis(...)` call in `main.typ`; the current placeholder is not an official declaration.
- **Unused material:** remove its argument from `main.typ` or clear the corresponding content. A heading in a chapter remains visible even when its body is empty.

The CSV values, flowchart, formulas, and bibliography demonstrate syntax only.
Replace them with your work. Complete the ordinary and extended abstracts after
your results are final; the starter does not satisfy thesis length requirements.

## Maintaining the template

Keep manuscript code dependent on the public `template/thesis.typ` entrypoint.
Its exported `thesis`, `summary`, `appendix`, `three-line-table`, and `unnumbered`
interfaces keep chapter imports stable when internal modules change.

| Module in `template/` | Responsibility |
| --- | --- |
| `thesis.typ` | Public rendering entrypoint and writing helpers |
| `common.typ` | Fonts, document style, headings, fixed lines, tables, and appendices |
| `objects.typ` | Figure, table, and equation numbering and references |
| `bachelor.typ` | Bachelor cover, forms, and manuscript layout |
| `master.typ` | Master front matter, anonymous output, manuscript layout, and B5 summary |
| `master-sample.typ` | Historical master cover and title-page layout |
| `journal.typ` | Full and lite journal article layout, headers, figures, and English abstract placement |
| `headers.typ` | Running chapter headers for thesis presets |
| `presets.typ` | JSON schema validation, inheritance, units, and layout decoding |
| `config.typ` | Configuration resolution and compiler input overrides |

Run `python3 scripts/verify.py` after modifying shared thesis layout. It builds the
thesis outputs and uses isolated fixtures to check numbering, privacy, and spacing.
For journal layout, build both `journal` and `journal-lite` and review their rendered
pages as described in [the journal guide](journal.md).
