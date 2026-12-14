// SPDX-License-Identifier: GPL-3.0-or-later
// Structural reconstruction of the supplied 2024 sample, using separately supplied school artwork.
#import "common.typ": active-fonts, cover-school-name

#let sample-cover(c) = {
  let f = active-fonts(c)
  let review = c.edition == "review"
  set par(first-line-indent: 0pt, justify: false)
  [分类号：#c.classification]
  v(1cm)
  align(center, cover-school-name(c))
  v(1.4cm)
  align(center, text(font: f.song, size: c.cover-degree-size, weight: "bold", tracking: 0.5em, c.document-label))
  v(1.4cm)
  align(center, table(
    columns: (2.8cm, 10cm), stroke: none, align: (center, center),
    inset: (x: 4pt, y: 10pt),
    text(font: f.song, weight: "bold")[题　目：],
    table.cell(stroke: (bottom: 0.6pt), text(font: f.song, size: c.cover-title-size, weight: "bold", c.title)),
    text(font: f.latin, weight: "bold")[Title:],
    table.cell(stroke: (bottom: 0.6pt), text(font: f.latin, size: c.cover-title-en-size, c.title-en)),
  ))
  v(1.4cm)
  let entries = (
    ("学科、专业", c.major),
    ("研究方向", c.direction),
    ..if review { () } else { (
      ("作者姓名", c.author),
      ("导师及职称", c.supervisor + "　" + c.supervisor-title),
    ) },
    ("论文提交期", c.submission-date),
    ..if review { () } else { (("授予学位期", c.award-date),) },
  )
  align(center, table(
    columns: (3.5cm, 8cm), column-gutter: 14pt,
    stroke: none, align: center, inset: (x: 4pt, y: 9pt),
    ..entries.map(((label, value)) => (
      text(font: f.song, size: 14pt, weight: "bold", grid(
        columns: (1fr, auto), column-gutter: 0pt,
        box(width: 100%, label.clusters().map(char => text(char)).join(h(1fr))),
        [：],
      )),
      table.cell(stroke: (bottom: 0.6pt), text(font: f.song, size: 14pt, weight: "bold", value)),
    )).flatten(),
  ))
}

#let sample-title-page(c) = {
  let f = active-fonts(c)
  set par(first-line-indent: 0pt, justify: false)
  // A single bounded block keeps the frame intact and anchors the date near its bottom.
  block(width: 100%, height: 100%, stroke: 0.5pt, inset: (x: 12pt, y: 24pt))[
    #align(center)[
      #v(0.8cm)
      #text(font: f.song, size: c.title-size, weight: "bold", c.title)
      #v(1cm)
      #if c.edition == "final" { c.author }
    ]
    #v(1fr)
    #align(center)[
      安徽师范大学#c.document-label
      #v(8pt)
      （#c.completion-date）
    ]
  ]
}
