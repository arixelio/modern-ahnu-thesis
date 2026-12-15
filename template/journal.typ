// SPDX-License-Identifier: GPL-3.0-or-later
#import "common.typ": active-fonts, fixed-lines, heading-number

#let journal-author(c, english: false) = {
  let value = if english { c.journal.authors-en } else { c.journal.authors }
  if value == auto { if english { c.author-en } else { c.author } } else { value }
}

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

#let journal-english(c, abstract, keywords) = {
  let f = active-fonts(c)
  let j = c.journal
  set align(left)
  set par(first-line-indent: 0pt, justify: false)
  v(c.english-title-above)
  pad(x: c.abstract-inset)[
    #align(center, text(font: f.latin, size: c.title-en-size, weight: "bold", c.title-en))
    #v(c.english-title-below)
    #align(center, text(font: f.latin, size: c.body-size, journal-author(c, english: true)))
    #v(c.english-author-below)
    #align(center, text(font: f.latin, style: "italic", size: c.affiliation-size)[(#j.affiliation-en)])
    #v(c.english-affiliation-below)
    #fixed-lines(size: c.body-size, line-height: c.abstract-line-height)[
      #set par(justify: true)
      #strong[Abstract: ]#abstract
    ]
    #v(c.abstract-below)
    #fixed-lines(size: c.body-size, line-height: c.abstract-line-height)[
      #strong[Keywords: ]#keywords.join("; ")
    ]
    #if c.at("show-editor", default: true) and j.editor != "" {
      v(c.editor-gap)
      align(right, text(size: c.metadata-size)[（责任编辑：#j.editor）])
    }
  ]
}

// Use native figures so numbering, links, and float ordering remain automatic.
#let journal-figure(body, caption-zh: [], caption-en: [], wide: false, kind: image, placement: auto) = {
  let caption = [#caption-zh#if caption-en != [] {
    linebreak()
    context [#if kind == table { [Table] } else { [Fig.] } #counter(figure.where(kind: kind)).display("1")#h(0.5em)#caption-en]
  }]
  let content = { set par(first-line-indent: 0pt); body }
  figure(content, kind: kind, caption: caption, scope: if wide { "parent" } else { "column" },
    placement: if placement == auto { if wide { top } else { none } } else { placement })
}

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
  } else {
    place(if c.english-placement == "auto" { auto } else if c.english-placement == "top" { top } else { bottom },
      scope: "parent", float: true, clearance: c.english-clearance,
      journal-english(c, abstract-en, keywords-en))
  }
}
