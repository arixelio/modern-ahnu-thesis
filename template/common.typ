// SPDX-License-Identifier: GPL-3.0-or-later
#let active-fonts(c) = if c.font-mode == "strict" { c.fonts } else { c.preview-fonts }

// Shared outer-cover wordmark; title pages and assessment forms keep their own text.
#let cover-school-name(c) = if "cover-school-image" in c {
  image(c.cover-school-image, width: c.at("cover-school-image-width", default: 7cm),
    alt: "安徽师范大学中文书法校名")
} else {
  text(font: active-fonts(c).hei, size: c.cover-school-size)[安徽师范大学]
}

#let heading-number(style) = if style == "numeric" { "1.1" } else if style == "chapter-chinese" {
  (..nums) => {
    let ns = nums.pos()
    if ns.len() == 1 { [第#numbering("一", ns.first())章] }
    else { numbering("1.1", ..ns) }
  }
} else {
  (..nums) => {
    let ns = nums.pos()
    let pattern = ("一、", "（一）", "1.", "（1）").at(calc.min(ns.len(), 4) - 1)
    numbering(pattern, ns.last())
  }
}

#let unnumbered(title) = heading(level: 1, numbering: none, title)

#let document-style(c, body) = {
  let confirmed = sys.inputs.at("fonts-confirmed", default: if c.fonts-confirmed { "true" } else { "false" }) == "true"
  assert(c.font-mode != "strict" or confirmed, message: "Strict font mode has not been confirmed. Verify the fonts or run scripts/build.py.")
  let f = active-fonts(c)
  set document(title: c.title, author: if c.edition == "review" { () } else { c.author }, date: none)
  set text(font: (f.latin, f.at(c.body-font)),
    size: c.body-size, lang: "zh", region: "CN")
  set par(justify: c.body-justify, first-line-indent: (amount: c.first-line-indent, all: true))
  show heading.where(level: 1): set align(c.chapter-align)
  show heading.where(level: 2): set align(c.section-align)
  show heading.where(level: 3): set align(c.section-align)
  show outline: it => {
    show heading.where(level: 1): set align(c.outline-title-align)
    it
  }
  body
}

// Use a negative bottom text edge so ordinary text baselines are exactly line-height apart.
#let fixed-lines(size: 12pt, line-height: 20pt, paragraph-gap: 0pt, body) = {
  assert(line-height >= size, message: "Fixed line height must not be smaller than the font size")
  set text(size: size, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(leading: line-height - size, spacing: line-height - size + paragraph-gap)
  body
}

#let contents(c) = fixed-lines(
  size: c.outline-size, line-height: c.outline-line-height, paragraph-gap: c.outline-gap,
  outline(title: c.outline-title, depth: c.outline-depth, indent: c.at("outline-indent", default: auto)),
)

// Native three-line table with repeating headers and rows expanded from arrays.
#let three-line-table(columns: (), header: (), ..cells) = table(
  columns: columns, align: center, stroke: none, inset: (x: 7pt, y: 5pt),
  table.hline(stroke: 0.8pt), table.header(..header),
  table.hline(stroke: 0.5pt), ..cells.pos(), table.hline(stroke: 0.8pt),
)

// Label appendices A, B, etc.; number their figures, tables, and equations separately from the main text.
#let appendix(title, body) = {
  counter("appendix").step()
  context {
    let letter = counter("appendix").display("A")
    heading(level: 1, numbering: none)[附录#letter　#title]
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering: n => letter + str(n))
    set math.equation(numbering: n => "(" + letter + str(n) + ")")
    body
  }
}
