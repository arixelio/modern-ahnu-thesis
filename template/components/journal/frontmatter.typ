// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, fixed-lines
#import "authors.typ": journal-author

#let journal-citation(c, english: false) = {
  let j = c.journal
  let supplied = if english { j.citation-en } else { j.citation-zh }
  if supplied != auto { return supplied }
  let last = if j.last-page == auto { context counter(page).final().first() } else { j.last-page }
  if english {
    [#journal-author(c, english: true). #(c.title-en)\[J\]. #(j.name-en), #(j.year), #(j.volume)\(#(j.issue)\): #(j.first-page)–#last.]
  } else {
    [#journal-author(c). #(c.title)\[J\]. #(j.name)，#(j.year)，#(j.volume)\(#(j.issue)\)：#(j.first-page)–#last.]
  }
}

#let journal-front(c, abstract, keywords) = {
  let f = active-fonts(c)
  let j = c.journal
  set par(first-line-indent: 0pt, justify: false)
  if c.at("show-journal-metadata", default: true) { fixed-lines(size: c.metadata-size, line-height: c.metadata-line-height)[
    #grid(columns: (1fr, auto), column-gutter: 8pt,
      [doi:#j.doi], [#text(font: f.hei)[文章编号：]#j.article-id])
    #block[#text(font: f.hei)[引用格式：]#journal-citation(c)]
    #grid(columns: (c.citation-indent, 1fr), column-gutter: 0pt,
      if j.qr-image == none { [] } else {
        image(j.qr-image, width: c.qr-size, height: c.qr-size, fit: "contain", alt: "文章二维码")
      },
      journal-citation(c, english: true),
    )
  ] }
  v(c.front-title-above)
  align(center, text(font: f.hei, size: c.title-size, weight: "bold", c.title))
  v(c.front-title-below)
  align(center, text(font: f.at(c.author-font), size: c.author-size, journal-author(c)))
  v(c.author-below)
  align(center, text(font: (f.latin, f.at(c.affiliation-font)), size: c.affiliation-size)[（#j.affiliation）])
  v(c.affiliation-below)
  pad(x: c.abstract-inset)[
    #set par(justify: true)
    #fixed-lines(size: c.body-size, line-height: c.abstract-line-height)[
      #text(font: f.hei)[摘　要：]#text(font: (f.latin, f.at(c.abstract-font)), abstract)
    ]
    #v(c.abstract-below)
    #fixed-lines(size: c.body-size, line-height: c.abstract-line-height)[
      #text(font: f.hei)[关键词：]#text(font: (f.latin, f.at(c.abstract-font)), keywords.join("；"))
    ]
    #if c.at("show-journal-metadata", default: true) {
      v(c.keyword-gap)
      text(font: f.hei)[中图分类号：]
      j.classification
      h(3em)
      text(font: f.hei)[文献标志码：]
      j.document-code
    }
  ]
}

#let journal-notes(c) = {
  let f = active-fonts(c)
  let j = c.journal
  set par(first-line-indent: 0pt, justify: false)
  pad(x: c.notes-inset)[
    #line(length: 25%, stroke: 0.5pt)
    #v(4pt)
    #fixed-lines(size: c.notes-size, line-height: c.notes-line-height)[
      收稿日期：#j.received-date\
      基金项目：#j.funding\
      Foundation: #j.funding-en\
      第一作者：#j.author-note
    ]
  ]
}
