// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, cover-school-name, document-style, fixed-lines, heading-number, contents, unnumbered

#let review-page(c, title, prompts) = {
  let f = active-fonts(c)
  set par(first-line-indent: 0pt, justify: false)
  align(center, text(font: f.hei, size: 16pt, title))
  v(12pt)
  table(
    columns: (2.5cm, 1fr), stroke: 0.5pt, inset: 8pt,
    [论文题目], [#c.title], [学生], [#c.author　#c.student-id],
    [学院专业], [#c.college　#c.major],
  )
  v(12pt)
  for prompt in prompts {
    block(width: 100%, height: 5.1cm, stroke: 0.5pt, inset: 10pt)[
      #prompt
      #v(1fr)
      #align(right)[签名：#h(2cm)日期：#h(2cm)]
    ]
    v(12pt)
  }
  text(size: 9pt)[Community reconstruction. Fields and layout require verification against the current college attachment. This form does not replace an official assessment.]
}

#let master-signature(c) = {
  let f = active-fonts(c)
  set par(first-line-indent: 0pt, justify: false)
  align(center, text(font: f.song, size: 18pt, weight: "bold")[学位论文答辩签名页])
  v(18pt)
  [论文题目：#c.title]
  v(12pt)
  [申请人：#c.author　　专业：#c.major]
  v(18pt)
  let rows = if c.committee.len() == 0 { range(5).map(_ => (name: "", title: "", affiliation: "")) } else { c.committee }
  table(columns: (1.5fr, 1fr, 2fr, 1fr), inset: 10pt, stroke: 0.5pt,
    table.header([姓名], [职称], [工作单位], [签名]),
    ..rows.map(row => (row.name, row.title, row.affiliation, [])).flatten(),
  )
  v(24pt)
  [答辩日期：#h(2cm)年#h(1cm)月#h(1cm)日]
  v(18pt)
  text(size: 10.5pt)[This page is a functional reconstruction. Verify committee size, roles, fields, and layout against the official form. Blank signature fields do not indicate a successful defense.]
}
