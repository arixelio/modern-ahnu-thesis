<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# modern-ahnu-thesis

An unofficial Anhui Normal University thesis template for Typst, supporting
bachelor’s and academic master’s theses, plus [journal article presets](docs/journal/README.md). Tested with Typst 0.15.1; no external
Typst packages required.

## Start writing

1. Choose **Use this template** on GitHub to create your thesis repository, or download the project.
2. Edit [`config.typ`](config.typ): choose a classified preset and fill in only the active manuscript’s details. The starter uses `journal/journal-lite`; see the [configuration guide](docs/configuration.md) before switching document types.
3. Fill in the chapter skeletons and syntax examples in [`content/`](content), add your data to [`data/`](data), and update [`references.bib`](references.bib).
4. Compile [`main.typ`](main.typ). It controls the order of the thesis sections.

**Typst web app:** upload the full project and set `main.typ` as the main file.

**Locally:** with Typst and Python 3 available, run from the repository root:

```sh
python3 scripts/build.py
```

PDFs go to `build/<category>-<preset>-<edition>-<output>.pdf`; the directory is created automatically.
Caches and temporary files go to `/tmp/codex-modern-ahnu-thesis-*`.
Use `--out build/thesis.pdf` to choose a filename. After filling in the corresponding configuration example, select other outputs:

```sh
python3 scripts/build.py --preset dissertation/master --edition review
python3 scripts/build.py --preset dissertation/master --output summary
python3 scripts/build.py --preset journal/journal
```

Tinymist exports also go to `build/` (reload the editor after changing workspace settings).
Without Python, create `build/` first, then run:
`typst compile --root . --font-path fonts main.typ build/main.pdf`.
See [font setup](fonts/README.md) if fonts are missing. No tools or fonts are installed automatically.


| Type | Presets | Guides and configuration examples |
| --- | --- | --- |
| Dissertation | `dissertation/bachelor`, `dissertation/life-sciences`, `dissertation/master`, `dissertation/master-2024` | [Dissertations](docs/dissertation/README.md) |
| Journal | `journal/journal`, `journal/journal-lite` | [Journal articles](docs/journal/README.md) |

List classified preset IDs with `python3 scripts/build.py --list-presets`.
Existing short IDs such as `master` remain supported. Old template entrypoints
(`thesis.typ`, `bachelor.typ`, `master.typ`, `master-sample.typ`) have been removed;
custom imports must use the new entrypoints or the shared `template/common.typ` helpers.

## Customization and scope

Core modules are organized by responsibility in [`template/`](template), with
`dissertation.typ` and `journal.typ` as the two rendering entrypoints. Components are split by responsibility under `template/components/`, rather than by preset. Most users only need to edit
`config.typ`, `content/`, `data/`, and `references.bib`; advanced layout settings live in [`presets/`](presets).
See the [writing guide](docs/writing.md), [preset customization](docs/presets.md), the [master’s guide](docs/dissertation/master.md),
and the [compliance checklist](docs/dissertation/compliance.md).
The optional [2024 master's sample preset](docs/dissertation/master-2024.md) reconstructs a historical thesis layout; it is not an official submission standard.
The `journal` preset provides publication metadata and journal branding; `journal-lite`
provides a simpler article layout without publication metadata. All presets share
`content/` and `references.bib`; document metadata lives in `config.typ`. Optional fields can be omitted; missing information required by the active layout produces a named error.

Check your program’s requirements before submission. Doctoral and professional
master’s formats are not fully supported. Replace all placeholders, syntax examples, and fictional bibliography entries.
**The 2027 bachelor’s requirements specify GB/T 7714—2025; the sample still uses the 2015 citation style.**

Maintainers: run `python3 scripts/verify.py` to verify builds and layout behavior.

## GitHub Actions

The [Build PDFs workflow](.github/workflows/build.yml) runs on pushes, pull requests,
and manual dispatch. It uses Typst 0.15.1 and runs `python3 scripts/build.py`
with no overrides: the preset, edition, output type, and font mode all follow
`config.typ`. The resulting PDF in `build/` is uploaded as the `thesis-pdf`
artifact (retained for 14 days).

CI downloads Noto CJK and Nimbus Roman fonts to `/tmp/modern-ahnu-thesis-ci-*`.
For additional fonts, such as the configured Fangzheng or Times New Roman fonts,
set the repository Actions secret `THESIS_FONTS_URL` to a downloadable ZIP archive
containing the full `.ttf`, `.otf`, or `.ttc` files you are authorized to use.
These files are loaded temporarily and are not included in the PDF artifact.
Secrets are unavailable to fork pull requests; such builds fail if required fonts
are missing. CI does not substitute fonts or run the full layout verification suite.

See [CONTRIBUTING.md](CONTRIBUTING.md) for documentation conventions and validation.

Code and presets: **GPL-3.0-or-later**. Original examples and documentation:
**CC BY-NC-SA 4.0**. See [LICENSE](LICENSE).
