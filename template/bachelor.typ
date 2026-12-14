// SPDX-License-Identifier: GPL-3.0-or-later
#import "common.typ": active-fonts, cover-school-name, document-style, fixed-lines, unnumbered, heading-number, contents
#import "objects.typ": numbered-objects
#import "headers.typ": chapter-header, chapter-header-ascent, header-mark

#let front-page(c) = {
  let f = active-fonts(c)
  set par(first-line-indent: 0pt, justify: false)
  align(center)[
    #v(1.2cm)
    #cover-school-name(c)
    #v(0.8cm)
    #text(font: f.hei, size: c.cover-degree-size, c.document-label)
    #v(1.6cm)
    #text(font: f.hei, size: c.cover-title-size, c.title)
    #v(1.6cm)
    #table(
      columns: (3.1cm, 8cm), stroke: none, inset: (y: 9pt), align: left,
      [学院], table.cell(stroke: (bottom: 0.5pt), [#c.college]),
      [专业], table.cell(stroke: (bottom: 0.5pt), [#c.major]),
      [学生姓名], table.cell(stroke: (bottom: 0.5pt), [#c.author]),
      [学号], table.cell(stroke: (bottom: 0.5pt), [#c.student-id]),
      [指导教师], table.cell(stroke: (bottom: 0.5pt), [#c.supervisor　职称：#c.supervisor-title]),
      [论文字数], table.cell(stroke: (bottom: 0.5pt), [#c.word-count]),
    )
    #v(1.5cm)
    完成日期：#c.date
  ]
}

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

#let bachelor-thesis(c, abstract-zh: [], abstract-en: [], keywords-zh: (), keywords-en: (),
  declaration: none, acknowledgements: [], symbols: [], references: [], appendices: [], body) = {
  assert(c.heading-style in ("numeric", "chinese", "chapter-chinese"), message: "Unknown heading-style")
  let f = active-fonts(c)
  show: document-style.with(c)
  set page(paper: c.paper, margin: c.margin, header: none, footer: none)
  front-page(c)
  pagebreak()
  if c.include-forms {
    review-page(c, "本科毕业论文（设计）评定意见", ([指导教师评语], [初评成绩及意见]))
    pagebreak()
    review-page(c, "本科毕业论文（设计）评阅意见", ([评阅教师评语], [评阅成绩及意见]))
    pagebreak()
    review-page(c, "本科毕业论文（设计）综合评定", ([答辩小组意见], [学院审核意见及最终成绩]))
    pagebreak()
  }
  show: fixed-lines.with(size: c.body-size, line-height: c.body-line-height, paragraph-gap: c.paragraph-gap)
  set page(footer: context align(c.footer-align, text(font: f.at(c.body-font), size: c.footer-size, counter(page).display(c.front-numbering))))
  counter(page).update(1)
  contents(c)
  pagebreak()
  set page(footer: context align(c.footer-align, text(font: f.at(c.body-font), size: c.footer-size, counter(page).display(c.body-numbering))),
    header: if c.at("show-chapter-header", default: false) { chapter-header(c) } else { none },
    header-ascent: chapter-header-ascent(c))
  counter(page).update(1)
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
  align(center, text(font: f.hei, size: c.title-size, c.title))
  v(12pt)
  align(center, text(font: f.song)[#c.author，#c.college])
  v(12pt)
  header-mark([摘　要])
  block[
    #text(font: f.hei, size: 14pt)[摘　要：]#abstract-zh
  ]
  block[#text(font: f.hei, size: 14pt)[关键词：]#keywords-zh.join("；")]
  v(12pt)
  align(center, text(font: f.latin, size: c.title-en-size, weight: "bold", c.title-en))
  v(12pt)
  align(center, text(font: f.latin)[#c.author-en, #c.college-en])
  v(12pt)
  header-mark([Abstract])
  block[#text(font: f.latin, size: 14pt, weight: "bold")[Abstract: ]#abstract-en]
  block[#text(font: f.latin, size: 14pt, weight: "bold")[Key words: ]#keywords-en.join("; ")]
  v(12pt)
  metadata("ahnu-body-start")
  body
  if symbols != [] and c.include-symbols { unnumbered[符号表]; symbols }
  references
  appendices
  if acknowledgements != [] { unnumbered[致谢]; acknowledgements }
}
