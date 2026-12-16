// SPDX-License-Identifier: GPL-3.0-or-later
#import "metadata.typ": controls, metadata-defaults, validate-metadata
#import "presets.typ": load-preset, merge, decode-layout, validate-layout

// Merge order: JSON inheritance chain, then user layout overrides recursively. Metadata stays separate.
#let resolve-config(settings) = {
  let s = merge(controls, settings)
  let reference = if s.preset == auto { if s.degree == auto { "bachelor" } else { s.degree } } else { s.preset }
  let preset = load-preset(reference)
  let degree = preset.degree
  let kind = preset.kind
  s = merge(metadata-defaults(kind), s)
  let output = if s.output == auto { if kind == "journal" { "article" } else { "thesis" } } else { s.output }
  assert(s.degree == auto or s.degree == degree, message: "degree conflicts with the preset; set degree or preset to auto")
  assert(s.edition in ("final", "review"), message: "edition must be final or review")
  assert(if kind == "journal" { output == "article" } else { output in ("thesis", "summary") },
    message: "Journal presets require article output; thesis presets require thesis or summary")
  assert(s.font-mode in ("preview", "strict"), message: "font-mode must be preview or strict")
  assert(degree != "bachelor" or s.edition == "final", message: "Anonymous review output is not supported for bachelor theses")
  assert(output != "summary" or degree == "master", message: "The summary output is available for master theses only")
  assert(kind != "journal" or s.edition == "final", message: "Journal review output is not implemented")
  let p = merge(preset.layout, decode-layout(s.layout))
  validate-layout(p, if kind == "journal" { "journal" } else { degree })
  let style = if s.heading-style == auto { p.heading-style } else { s.heading-style }
  assert(style in ("numeric", "chinese", "chapter-chinese"), message: "Unknown heading-style")
  let select-fonts(fonts) = {
    let selected = (:)
    let roles = (("latin", "song", "hei", p.body-font, p.chapter-font, p.section-font, p.caption-font) +
      if kind == "journal" { (p.author-font, p.affiliation-font, p.abstract-font) } else { () })
    for role in roles {
      selected.insert(role, fonts.at(role))
    }
    selected
  }
  let resolved = (
    ..s, ..p,
    kind: kind, degree: degree, edition: s.edition, output: output, font-mode: s.font-mode,
    preset-name: preset.name, preset-path: preset.path, preset-sources: preset.sources, preset-notes: preset.notes,
    heading-style: style,
    fonts: select-fonts(p.fonts), preview-fonts: select-fonts(p.preview-fonts),
    ..if kind == "journal" { (:) } else { (
      degree-name: if s.degree-name == auto { if degree == "bachelor" { "学士" } else { "硕士" } } else { s.degree-name },
      submission-date: if s.submission-date == auto { s.date } else { s.submission-date },
      completion-date: if s.completion-date == auto { s.date } else { s.completion-date },
    ) },
  )
  validate-metadata(resolved)
  resolved
}

// Apply compiler inputs without exposing resolution logic in the writing configuration.
#let configure(settings) = {
  let settings = merge(controls, settings)
  resolve-config((..settings,
    preset: sys.inputs.at("preset", default: settings.preset),
    degree: sys.inputs.at("degree", default: settings.degree),
    heading-style: sys.inputs.at("heading-style", default: settings.heading-style),
    edition: sys.inputs.at("edition", default: settings.edition),
    output: sys.inputs.at("output", default: settings.output),
    font-mode: sys.inputs.at("font-mode", default: settings.font-mode),
  ))
}
