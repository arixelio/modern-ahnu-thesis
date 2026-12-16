// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, cover-school-name, document-style, fixed-lines, heading-number, contents, unnumbered
#import "objects.typ": numbered-objects

#let bachelor-body(c, body) = {
  let f = active-fonts(c)
  set heading(numbering: heading-number(c.heading-style))
  show heading: it => {
    set par(first-line-indent: 0pt)
    block(above: if it.level == 1 { c.chapter-above } else { c.section-above },
      below: if it.level == 1 { c.chapter-below } else { c.section-below }, text(
      font: f.at(if it.level == 1 { c.chapter-font } else { c.section-font }),
      size: if it.level == 1 { c.chapter-size } else { c.section-size },
      weight: if it.level == 1 { c.chapter-weight } else { c.section-weight }, it))
  }
  show: numbered-objects.with(c.object-numbering)
  set figure(gap: c.figure-gap)
  show figure: it => block(above: c.figure-above, below: c.figure-below, it)
  show figure.caption: set text(font: f.at(c.caption-font), size: c.caption-size, weight: c.caption-weight)
  show figure.where(kind: image): set figure.caption(position: c.figure-caption-position)
  show figure.where(kind: table): set figure.caption(position: c.table-caption-position)
  show table: set text(size: c.table-size)
  show math.equation: set text(font: "New Computer Modern Math")
  show math.equation.where(block: true): it => block(above: c.equation-above, below: c.equation-below, it)
  set cite(style: c.bibliography-style)
  show bibliography: set text(font: (f.latin, f.song), size: c.bibliography-size)
  show bibliography: set par(first-line-indent: 0pt)
  body
}

#let master-body(c, body) = {
  let f = active-fonts(c)
  show: numbered-objects.with(c.object-numbering, separator: c.at("object-separator", default: "."))
  set heading(numbering: heading-number(c.heading-style),
    supplement: if c.heading-style == "chapter-chinese" { [] } else { auto })
  show heading: it => {
    if c.chapter-new-page and it.level == 1 {
      pagebreak(weak: true)
      if "chapter-start-space" in c { v(c.chapter-start-space) }
    }
    set par(first-line-indent: 0pt)
    block(above: if it.level == 1 { c.chapter-above } else { c.section-above },
      below: if it.level == 1 { c.chapter-below } else { c.section-below }, text(
      font: f.at(if it.level == 1 { c.chapter-font } else { c.section-font }),
      size: if it.level == 1 { c.chapter-size } else if it.level == 2 { c.section-size } else { c.body-size },
      weight: if it.level == 1 { c.chapter-weight } else { c.section-weight }, it))
  }
  set figure(gap: c.figure-gap)
  show figure: it => block(above: c.figure-above, below: c.figure-below, it)
  show figure.caption: it => {
    set text(font: (f.latin, f.at(c.caption-font)), weight: c.caption-weight)
    fixed-lines(size: c.caption-size, line-height: c.table-line-height, it)
  }
  show figure.where(kind: image): set figure.caption(position: c.figure-caption-position)
  show figure.where(kind: table): set figure.caption(position: c.table-caption-position)
  show table: it => fixed-lines(size: c.table-size, line-height: c.table-line-height, it)
  show math.equation: set text(font: "New Computer Modern Math")
  show math.equation.where(block: true): it => block(above: c.equation-above, below: c.equation-below, it)
  set cite(style: c.bibliography-style)
  // The built-in GB/T style already emits superscripts. Normalize their metrics
  // instead of wrapping cite elements (which are realized as citation groups).
  let synthetic = c.at("synthesized-superscripts", default: false)
  set super(typographic: not synthetic, baseline: if synthetic { -0.4em } else { auto },
    size: if synthetic { 0.7em } else { auto })
  show bibliography: set text(font: (f.latin, f.song), size: c.bibliography-size)
  show bibliography: set par(first-line-indent: 0pt)
  show bibliography: it => {
    if "bibliography-title-size" in c {
      show heading: h => {
        pagebreak(weak: true)
        if "bibliography-start-space" in c { v(c.bibliography-start-space) }
        set align(c.at("bibliography-title-align", default: left))
        block(below: 14pt, text(font: f.song, size: c.bibliography-title-size, weight: "bold", h.body))
      }
      it
    } else { it }
  }
  body
}
