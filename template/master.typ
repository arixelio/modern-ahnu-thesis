// SPDX-License-Identifier: GPL-3.0-or-later
#import "common.typ": active-fonts, document-style, fixed-lines, heading-number, contents
#import "objects.typ": numbered-objects

#let master-environment(c, body) = {
  show: document-style.with(c)
  show: fixed-lines.with(size: c.body-size, line-height: c.body-line-height, paragraph-gap: c.paragraph-gap)
  body
}

#let master-cover(c) = {
  let f = active-fonts(c)
  let review = c.edition == "review"
  set par(first-line-indent: 0pt, justify: false)
  grid(columns: (1fr, 1fr),
    [分类号：#c.classification], align(right, if not review { [学号：#c.student-id] }))
  align(center)[
    #v(1cm)
    #text(font: f.hei, size: c.cover-school-size)[安徽师范大学]
    #v(0.7cm)
    #text(font: f.song, size: c.cover-degree-size, weight: "bold", c.document-label)
    #v(1.2cm)
    #text(font: f.hei, size: c.cover-title-size, c.title)
    #v(0.5cm)
    #text(font: f.latin, size: c.cover-title-en-size, c.title-en)
    #v(1cm)
    #table(
      columns: (3cm, 8cm), stroke: none, inset: (y: 6pt), align: left,
      [学院], [#c.college], [学科], [#c.discipline], [专业], [#c.major], [研究方向], [#c.direction],
      ..if review { () } else { ([作者], [#c.author], [指导教师], [#c.supervisor　#c.supervisor-title]) },
      [提交日期], [#c.submission-date],
      ..if review { () } else { ([授予学位日期], [#c.award-date]) },
    )
    #v(0.7cm)
    #text(size: 9pt)[Community cover reconstruction; not yet checked against the official 2025 style attachment]
  ]
}

#let master-title-page(c) = {
  let f = active-fonts(c)
  set par(first-line-indent: 0pt, justify: false)
  align(center)[
    #v(2cm)
    #text(font: f.song, size: c.title-size, weight: "bold", c.title)
    #v(0.8cm)
    #text(font: f.latin, size: c.title-en-size, c.title-en)
    #v(1.2cm)
    #if c.edition == "final" { [#c.author　#c.author-en] }
    #v(1cm)
    安徽师范大学
    #v(0.6cm)
    #c.degree-name 学位论文
    #v(0.6cm)
    专业：#c.major
    #v(1cm)
    #c.completion-date
  ]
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

#let master-thesis(c, abstract-zh: [], abstract-en: [], keywords-zh: (), keywords-en: (),
  declaration: none, acknowledgements: [], symbols: [], references: [], appendices: [], body) = {
  let f = active-fonts(c)
  let review = c.edition == "review"
  show: master-environment.with(c)
  set page(paper: c.paper, margin: c.margin, header: none, footer: none)
  master-cover(c)
  pagebreak()
  master-title-page(c)
  pagebreak()
  if not review {
    master-signature(c)
    pagebreak()
    if declaration != none or c.show-statement-placeholder {
      align(center, text(font: f.song, size: 18pt, weight: "bold")[声明与授权材料])
      v(20pt)
      if declaration != none { declaration } else {
        [Insert the official university declaration and authorization text here. The 2025 style attachment has not been reviewed, so this example supplies no substitute declaration. Obtain the official text and verify the page position and signature area.]
      }
      pagebreak()
    }
  }
  set page(footer: context align(c.footer-align, text(size: c.footer-size, counter(page).display(c.front-numbering))))
  counter(page).update(1)
  align(center, text(font: f.song, size: c.chapter-size, weight: "bold")[摘　要])
  v(18pt)
  abstract-zh
  v(12pt)
  block[#strong[关键词：]#keywords-zh.join("；")]
  pagebreak()
  align(center, text(font: f.latin, size: c.chapter-size, weight: "bold")[Abstract])
  v(18pt)
  abstract-en
  v(12pt)
  block[#strong[Key words: ]#keywords-en.join("; ")]
  pagebreak()
  contents(c)
  pagebreak()
  counter(page).update(1)
  set page(footer: context align(c.footer-align, text(size: c.footer-size, counter(page).display(c.body-numbering))))
  show: numbered-objects.with(c.object-numbering)
  set heading(numbering: heading-number(c.heading-style))
  show heading: it => {
    if c.chapter-new-page and it.level == 1 { pagebreak(weak: true) }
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
  show bibliography: set text(font: (f.latin, f.song), size: c.bibliography-size)
  show bibliography: set par(first-line-indent: 0pt)
  body
  if not review and acknowledgements != [] {
    heading(level: 1, numbering: none)[致谢]
    acknowledgements
  }
  if symbols != [] and c.include-symbols {
    heading(level: 1, numbering: none)[符号表]
    symbols
  }
  for (title, kind) in (([插图表], image), ([表格清单], table)) {
    context {
      let target = figure.where(kind: kind)
      if query(target).len() > 0 {
        heading(level: 1, numbering: none, title)
        outline(target: target, title: none)
      }
    }
  }
  references
  appendices
}

#let master-summary(c, body) = {
  let f = active-fonts(c)
  show: master-environment.with(c)
  set page(paper: c.summary-paper, margin: c.summary-margin, header: none,
    footer: context align(c.footer-align, text(size: c.footer-size, counter(page).display(c.body-numbering))))
  align(center, text(font: f.song, size: c.summary-title-size, weight: "bold", c.title))
  v(12pt)
  align(center)[硕士学位论文详细摘要]
  if c.edition == "final" { align(center)[#c.author　#c.college] }
  v(16pt)
  set heading(numbering: none, outlined: false)
  show heading: it => block(above: 12pt, below: 8pt, text(font: f.hei, size: 14pt, it))
  body
}
