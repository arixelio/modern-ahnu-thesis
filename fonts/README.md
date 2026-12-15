<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fonts

Place full font files that you are authorized to use in this directory. Font files
are excluded from Git and are not distributed with the template. The local build
script checks font availability without downloading or installing fonts.

| Preset | Preview families | Strict families |
| --- | --- | --- |
| Bachelor | Noto Serif CJK SC, Noto Sans CJK SC, Libertinus Serif | SimSun, FangSong, SimHei, Times New Roman |
| Master | Noto Serif CJK SC, Noto Sans CJK SC, Libertinus Serif | SimSun, SimHei, Times New Roman |
| Journal and journal-lite | FZShuSong-Z01, FZHei-B01, FZFangSong-Z02, FZKai-Z03, Nimbus Roman | Same Chinese families, with Times New Roman for Latin text |

Custom font roles may change the required families. Math uses Typst's embedded
New Computer Modern Math font. See the [journal guide](../docs/journal.md) for
Fangzheng font setup. Noto fonts provide preview typography, not exact replacements
for the strict Chinese families.

Configure family names in the preset's `fonts` or `preview-fonts` object, or override
them through `layout` in `config.typ`. File names do not determine family names.
Inspect the available families with:

```sh
typst fonts --font-path fonts
```

## Editor and command-line builds

The workspace's `.vscode/settings.json` configures Tinymist to search
`${workspaceFolder}/fonts`. After adding fonts or changing the search path, run
**Developer: Reload Window**, then refresh the preview or export again.
Direct Typst CLI calls must include `--font-path fonts`.

For a strict local build, run `python3 scripts/build.py --font-mode strict`.
For the Typst web app, upload the font files, check compiler diagnostics and the
rendered output, then set `font-mode: "strict"` and `fonts-confirmed: true`.
The web confirmation is a manual declaration; the template cannot enumerate
all fonts available to the compiler.

## GitHub Actions

Additional CI fonts are supplied through the `THESIS_FONTS_URL` Actions secret.
See the [workflow setup](../README.md#github-actions). Embedded PDF font subsets
are not suitable replacements for full font files.
