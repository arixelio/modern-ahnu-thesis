<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# modern-ahnu-thesis

An unofficial Anhui Normal University thesis template for Typst, supporting
bachelor’s and academic master’s theses, plus [journal article presets](docs/journal.md). Tested with Typst 0.15.1; no external
Typst packages required.

## Start writing

1. Choose **Use this template** on GitHub to create your thesis repository, or download the project.
2. Edit [`config.typ`](config.typ): fill in your details and choose a preset (`bachelor`, `master`, `master-2024`, `life-sciences`, `journal`, or `journal-lite`).
3. Fill in the chapter skeletons and syntax examples in [`content/`](content/), add your data to [`data/`](data/), and update [`references.bib`](references.bib).
4. Compile [`main.typ`](main.typ). It controls the order of the thesis sections.

**Typst web app:** upload the full project and set `main.typ` as the main file.

**Locally:** with Typst and Python 3 available, run from the repository root:

```sh
python3 scripts/build.py
```

PDFs go to `build/<preset>-<edition>-<output>.pdf`; the directory is created automatically.
Caches and temporary files go to `/tmp/modern-ahnu-thesis-*`.
Use `--out build/thesis.pdf` to choose a filename. For other outputs:

```sh
python3 scripts/build.py --preset master --edition review
python3 scripts/build.py --preset master --output summary
python3 scripts/build.py --preset journal
```

Tinymist exports also go to `build/` (reload the editor after changing workspace settings).
Without Python, create `build/` first, then run:
`typst compile --root . --font-path fonts main.typ build/main.pdf`.
See [font setup](fonts/README.md) if fonts are missing. No tools or fonts are installed automatically.

## Customization and scope

Core modules are organized by responsibility in [`template/`](template/), with
`thesis.typ` as the public entrypoint. Most users only need to edit
`config.typ`, `content/`, `data/`, and `references.bib`; advanced layout settings live in [`presets/`](presets/).
See the [writing guide](docs/writing.md), [preset customization](docs/presets.md), the [master’s guide](docs/master.md),
and the [compliance checklist](docs/compliance.md).
The optional [2024 master's sample preset](docs/master-2024.md) reconstructs a historical thesis layout; it is not an official submission standard.
The `journal` preset provides publication metadata and journal branding; `journal-lite`
provides a simpler article layout without publication metadata. All presets share
`content/` and `references.bib`; document metadata lives in `config.typ`.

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
