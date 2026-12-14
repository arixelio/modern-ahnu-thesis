<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# modern-ahnu-thesis

An unofficial Anhui Normal University thesis template for Typst, supporting
bachelor’s and academic master’s theses, plus a [journal article preset](docs/journal.md). Tested with Typst 0.15.1; no external
Typst packages required.

## Start writing

1. Choose **Use this template** on GitHub to create your thesis repository, or download the project.
2. Edit [`config.typ`](config.typ): fill in your details and choose a preset (`bachelor`, `master`, `master-2024`, `life-sciences`, or `journal`).
3. Fill in the chapter skeletons and syntax examples in [`content/`](content/), add your data to [`data/`](data/), and update [`references.bib`](references.bib).
4. Compile [`main.typ`](main.typ). It controls the order of the thesis sections.

**Typst web app:** upload the full project and set `main.typ` as the main file.

**Locally:** with Typst and Python 3 available, run from the repository root:

```sh
python3 scripts/build.py
```

PDFs and caches go to a new `/tmp/codex-modern-ahnu-thesis-*` directory.
Use `--out thesis.pdf` to save a PDF in the repository. For other outputs:

```sh
python3 scripts/build.py --preset master --edition review
python3 scripts/build.py --preset master --output summary
python3 scripts/build.py --preset journal
```

Without Python: `typst compile --root . --font-path fonts main.typ /tmp/ahnu.pdf`.
See [font setup](fonts/README.md) if fonts are missing. No tools or fonts are installed automatically.

## Customization and scope

Core modules are organized by responsibility in [`template/`](template/), with
`thesis.typ` as the public entrypoint. Most users only need to edit
`config.typ`, `content/`, `data/`, and `references.bib`; advanced layout settings live in [`presets/`](presets/).
See the [writing guide](docs/writing.md), [preset customization](docs/presets.md), the [master’s guide](docs/master.md),
and the [compliance checklist](docs/compliance.md).
The optional [2024 master's sample preset](docs/master-2024.md) reconstructs a historical thesis layout; it is not an official submission standard.
The `journal` preset reconstructs the supplied PDF layout with Anhui Normal University journal branding. All presets share `content/` and `references.bib`; publication metadata lives in `config.typ`.

Check your program’s requirements before submission. Doctoral and professional
master’s formats are not fully supported. Replace all placeholders, syntax examples, and fictional bibliography entries.
**The 2027 bachelor’s requirements specify GB/T 7714—2025; the sample still uses the 2015 citation style.**

Maintainers: run `python3 scripts/verify.py` to verify builds and layout behavior.

Code and presets: **GPL-3.0-or-later**. Original examples and documentation:
**CC BY-NC-SA 4.0**. See [LICENSE](LICENSE).
