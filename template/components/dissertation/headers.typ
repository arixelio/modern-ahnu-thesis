// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts

// Keep the header at the same physical position for different body margins.
#let chapter-header-ascent(c) = (
  c.margin.top - c.at("header-top", default: 1.5cm) -
  c.at("header-size", default: 10.5pt) - c.at("header-gap", default: 4pt)
)

#let header-mark(title) = metadata((kind: "ahnu-running-title", title: title))

#let chapter-header(c) = context {
  let starts = query(metadata.where(value: "ahnu-body-start"))
  let page = here().page()
  let chapters = if starts.len() > 0 {
    query(heading.where(level: 1).after(starts.first().location()))
  } else { () }
  let marks = query(metadata).filter(it => type(it.value) == dictionary and
    it.value.at("kind", default: none) == "ahnu-running-title")
  let marks-on-page = marks.filter(it => it.location().page() == page)
  let previous-marks = marks.filter(it => it.location().page() < page)
  let on-page = chapters.filter(it => it.location().page() == page)
  let preceding = chapters.filter(it => it.location().page() < page)
  let current = if marks-on-page.len() > 0 { marks-on-page.first() }
    else if on-page.len() > 0 { on-page.first() }
    else if preceding.len() > 0 { preceding.last() }
    else if previous-marks.len() > 0 { previous-marks.last() } else { none }
  if current == none { return [] }
  let title = if current.func() == metadata { current.value.title }
    else if current.numbering == none { current.body } else {
    let number = numbering(current.numbering, ..counter(heading).at(current.location()))
    [#number#h(1em)#current.body]
  }
  let f = active-fonts(c)
  set text(font: (f.latin, f.song), size: c.at("header-size", default: 10.5pt),
    weight: "regular", top-edge: 0.8em, bottom-edge: 0.2em)
  set par(first-line-indent: 0pt, justify: false, leading: 0pt, spacing: 0pt)
  grid(columns: (1fr,), row-gutter: c.at("header-gap", default: 4pt),
    align(center, title),
    line(length: 100%, stroke: c.at("header-rule-thickness", default: 0.75pt)),
  )
}
