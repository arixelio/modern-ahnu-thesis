// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, fixed-lines

#let journal-header(c) = context {
  let j = c.journal
  let f = active-fonts(c)
  let n = j.first-page + here().page() - 1
  let first = here().page() == 1
  set text(font: (f.latin, f.song), size: c.header-size, weight: "regular", top-edge: 0.8em, bottom-edge: 0.2em)
  set par(first-line-indent: 0pt, justify: false, leading: 0pt, spacing: 0pt)
  let mode = c.at("journal-header-mode", default: "journal")
  if mode != "journal" {
    let title = []
    if mode == "custom" { title = c.at("journal-header-text", default: "") }
    if mode == "chapter" and not first {
      let chapters = query(heading.where(level: 1))
      let on-page = chapters.filter(it => it.location().page() == here().page())
      let preceding = chapters.filter(it => it.location().page() < here().page())
      let current = if on-page.len() > 0 { on-page.first() }
        else if preceding.len() > 0 { preceding.last() } else { none }
      if current != none {
        title = if current.numbering == none { current.body } else {
          let number = numbering(current.numbering, ..counter(heading).at(current.location()))
          [#number#h(1em)#current.body]
        }
      }
    }
    let label = if c.at("show-header-page-number", default: false) {
      grid(columns: (1fr, auto, 1fr), [], title, align(right, str(n)))
    } else { align(center, title) }
    return grid(columns: (1fr,), row-gutter: c.header-gap,
      block(width: 100%, height: c.header-size, label),
      line(length: 100%, stroke: c.header-rule-thickness),
    )
  }
  if first {
    set par(leading: c.masthead-line-height - c.header-size)
    grid(columns: (1fr,), row-gutter: c.masthead-gap,
      grid(columns: (c.masthead-left-width, 1fr, c.masthead-right-width, 10pt), column-gutter: 4pt,
        align(center)[第#j.volume 卷 第#j.issue 期\ #j.year 年#j.month 月],
        align(center)[#text(font: f.hei, tracking: 0.45em, j.name)\ #j.name-en],
        align(center)[Vol. #j.volume No. #j.issue\ #j.date-en],
        align(bottom + right, str(n)),
      ),
      grid(columns: (1fr,), row-gutter: c.header-rule-gap,
        line(length: 100%, stroke: c.header-rule-thickness),
        line(length: 100%, stroke: c.header-rule-thickness)),
    )
  } else {
    let title = if j.running-title == auto { c.title } else { j.running-title }
    let author = if j.running-author == auto { c.author } else { j.running-author }
    grid(columns: (1fr,), row-gutter: c.header-gap,
      grid(columns: (auto, 1fr, auto), column-gutter: 12pt,
      if calc.odd(n) { [第#j.volume 卷 第#j.issue 期] } else { str(n) },
      align(center, if calc.odd(n) { [#author：#title] } else { j.name }),
      if calc.odd(n) { str(n) } else { [#j.year 年#j.month 月] },
      ),
      line(length: 100%, stroke: c.header-rule-thickness),
    )
  }
}
