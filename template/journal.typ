// SPDX-License-Identifier: GPL-3.0-or-later
#import "common.typ": active-fonts, fixed-lines, heading-number, three-line-table
#import "components/journal/headers.typ": journal-header
#import "components/journal/frontmatter.typ": journal-front, journal-notes
#import "components/journal/backmatter.typ": journal-english
#import "components/journal/figures.typ": journal-figure

#let journal(c, abstract-zh: [], abstract-en: [], keywords-zh: (), keywords-en: (), references: [], body) = {
  assert(c.kind == "journal" and c.output == "article", message: "The journal renderer requires kind journal and article output")
  let confirmed = sys.inputs.at("fonts-confirmed", default: if c.fonts-confirmed { "true" } else { "false" }) == "true"
  assert(c.font-mode != "strict" or confirmed, message: "Strict font mode has not been confirmed. Verify the fonts or run scripts/build.py.")
  let f = active-fonts(c)
  assert(type(c.journal.first-page) == int and c.journal.first-page > 0, message: "journal.first-page must be a positive integer")
  set document(title: c.title, author: c.author, date: none)
  set page(width: c.page-width, height: c.page-height, margin: c.margin, columns: c.journal-columns,
    header: journal-header(c), header-ascent: c.header-ascent, footer: none, numbering: none)
  set columns(gutter: c.column-gutter)
  counter(page).update(c.journal.first-page)
  set text(font: (f.latin, f.at(c.body-font)), size: c.body-size, lang: "zh", region: "CN")
  set par(justify: c.body-justify, first-line-indent: (amount: c.first-line-indent, all: true))
  show: fixed-lines.with(size: c.body-size, line-height: c.body-line-height, paragraph-gap: c.paragraph-gap)
  set heading(numbering: heading-number(c.heading-style), supplement: [节])
  show heading: it => context {
    if c.journal-columns == 2 and it.level == 1 and it.numbering != none {
      let chapter = counter(heading).at(it.location()).first()
      if chapter in c.at("journal-column-break-before", default: ()) {
        if c.english-placement == "after-body" { metadata("ahnu-journal-column-end") }
        colbreak(weak: true)
      }
    }
    set par(first-line-indent: 0pt)
    block(above: if it.level == 1 { c.chapter-above } else { c.section-above },
      below: if it.level == 1 { c.chapter-below } else { c.section-below },
      text(font: f.at(if it.level == 1 { c.chapter-font } else { c.section-font }),
        size: if it.level == 1 { c.chapter-size } else { c.section-size },
        weight: if it.level == 1 { c.chapter-weight } else { c.section-weight }, it))
  }
  set figure(numbering: "1", gap: c.figure-gap)
  show figure: set block(above: c.figure-above, below: c.figure-below)
  show figure.caption: it => {
    set text(font: (f.latin, f.at(c.caption-font)), weight: c.caption-weight)
    set par(first-line-indent: 0pt, justify: false)
    fixed-lines(size: c.caption-size, line-height: c.caption-line-height,
      align(center)[#if it.numbering != none { [#it.supplement#h(0.5em)#context it.counter.display(it.numbering)#h(0.5em)] }#it.body])
  }
  show figure.where(kind: table): set figure.caption(position: top)
  show table: it => fixed-lines(size: c.table-size, line-height: c.table-line-height, it)
  set math.equation(numbering: "(1)")
  set cite(style: c.bibliography-style)
  set super(typographic: false, size: 0.6em, baseline: -0.45em)
  show bibliography: it => {
    show heading: h => block(above: 6pt, below: 6pt, text(font: f.hei, size: c.bibliography-size, weight: "bold", h.body))
    set text(font: (f.latin, f.song))
    set par(first-line-indent: 0pt)
    fixed-lines(size: c.bibliography-size, line-height: c.bibliography-line-height, it)
  }
  place(top, scope: "parent", float: true, clearance: c.front-clearance,
    journal-front(c, abstract-zh, keywords-zh))
  if c.show-first-notes {
    place(bottom, scope: "parent", float: true, clearance: c.notes-clearance, journal-notes(c))
  }
  body
  references
  place.flush()
  if c.english-placement == "after-body" {
    metadata("ahnu-journal-column-end")
    context {
      let english = journal-english(c, abstract-en, keywords-en)
      let width = c.page-width - c.margin.left - c.margin.right
      let height = measure(english, width: width).height
      let ends = query(metadata.where(value: "ahnu-journal-column-end"))
        .filter(it => it.location().page() == here().page())
      // An explicit column break records the end of the left column as well.
      // Without one, retain bottom placement so natural column overflow stays safe.
      let offset = if c.journal-columns == 1 or ends.len() > 1 {
        let bottom-y = ends.map(it => it.location().position().y).fold(0pt, calc.max)
        calc.max(0pt, c.page-height - c.margin.bottom - height - bottom-y - c.english-clearance)
      } else { 0pt }
      place(bottom, scope: "parent", float: true, clearance: c.english-clearance,
        dy: -offset, english)
    }
  } else if c.english-placement != "none" {
    place(if c.english-placement == "auto" { auto } else if c.english-placement == "top" { top } else { bottom },
      scope: "parent", float: true, clearance: c.english-clearance,
      journal-english(c, abstract-en, keywords-en))
  }
}
