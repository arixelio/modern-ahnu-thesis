// SPDX-License-Identifier: GPL-3.0-or-later
#import "template/presets.typ": load-preset, merge, decode-layout, validate-layout

// Single configuration entry point. Change degree to switch standards while retaining personal information.
#let settings = (
  preset: auto, // auto selects the degree base; or use bachelor/master/life-sciences or a custom JSON path
  degree: auto, // auto follows the preset; or select bachelor/master with preset set to auto
  heading-style: auto, // auto uses the preset default; numeric uses digits; chinese uses Chinese heading levels
  edition: "final", // final for submission; review for anonymous master review only
  output: "thesis", // thesis for the full thesis; summary for the master B5 extended abstract only

  title: "不同培养条件对微生物生长的影响",
  title-en: "Effects of Culture Conditions on Microbial Growth",
  author: "示例同学",
  author-en: "Shili Tongxue",
  student-id: "2023000000",
  college: "示例学院",
  college-en: "Example School",
  major: "示例专业", // Enter the major from your program; it is not inferred from the college or degree
  degree-name: auto, // auto displays the degree level only; enter your exact degree title if needed
  supervisor: "示例教师",
  supervisor-title: "副教授",
  date: "2027年5月", // Default date for the cover and master submission/completion fields
  word-count: "Enter the word count required by the university",

  // Master-only fields; ignored in bachelor mode.
  discipline: "示例学科",
  direction: "示例研究方向",
  classification: "To be assigned by the library",
  submission-date: auto,
  completion-date: auto,
  award-date: "To be completed by the university",
  committee: (), // (name: "", title: "", affiliation: "")

  font-mode: "preview", // preview uses open fonts; strict verifies the required fonts
  fonts-confirmed: false,

  // Override preset defaults only when needed, e.g. layout: (outline-depth: 2).
  // An empty dictionary uses the preset font sizes, margins, line spacing, and front matter settings.
  layout: (:),
)

// Merge order: JSON inheritance chain, then user layout overrides recursively. Metadata stays separate.
#let resolve-config(s) = {
  let reference = if s.preset == auto { if s.degree == auto { "bachelor" } else { s.degree } } else { s.preset }
  let preset = load-preset(reference)
  let degree = preset.degree
  assert(s.degree == auto or s.degree == degree, message: "degree conflicts with the preset; set degree or preset to auto")
  assert(s.edition in ("final", "review"), message: "edition must be final or review")
  assert(s.output in ("thesis", "summary"), message: "output must be thesis or summary")
  assert(s.font-mode in ("preview", "strict"), message: "font-mode must be preview or strict")
  assert(degree != "bachelor" or s.edition == "final", message: "Anonymous review output is not supported for bachelor theses")
  assert(degree == "master" or s.output == "thesis", message: "The summary output is available for master theses only")
  let p = merge(preset.layout, decode-layout(s.layout))
  validate-layout(p, degree)
  let style = if s.heading-style == auto { p.heading-style } else { s.heading-style }
  assert(style in ("numeric", "chinese"), message: "heading-style must be numeric or chinese")
  let select-fonts(fonts) = {
    let selected = (:)
    for role in ("latin", "song", "hei", p.body-font, p.chapter-font, p.section-font, p.caption-font) {
      selected.insert(role, fonts.at(role))
    }
    selected
  }
  (
    ..s, ..p,
    degree: degree, edition: s.edition, output: s.output, font-mode: s.font-mode,
    preset-name: preset.name, preset-path: preset.path, preset-sources: preset.sources, preset-notes: preset.notes,
    heading-style: style,
    fonts: select-fonts(p.fonts), preview-fonts: select-fonts(p.preview-fonts),
    degree-name: if s.degree-name == auto { if degree == "bachelor" { "学士" } else { "硕士" } } else { s.degree-name },
    submission-date: if s.submission-date == auto { s.date } else { s.submission-date },
    completion-date: if s.completion-date == auto { s.date } else { s.completion-date },
  )
}

#let config = resolve-config((..settings,
  preset: sys.inputs.at("preset", default: settings.preset),
  degree: sys.inputs.at("degree", default: settings.degree),
  heading-style: sys.inputs.at("heading-style", default: settings.heading-style),
  edition: sys.inputs.at("edition", default: settings.edition),
  output: sys.inputs.at("output", default: settings.output),
  font-mode: sys.inputs.at("font-mode", default: settings.font-mode),
))
