// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, cover-school-name, document-style, fixed-lines, heading-number, contents, unnumbered
#import "headers.typ": header-mark

#let bachelor-abstracts(c, abstract-zh, abstract-en, keywords-zh, keywords-en) = {
  let f = active-fonts(c)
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
}

#let master-frontmatter(c, abstract-zh, abstract-en, keywords-zh, keywords-en, abbreviations) = {
  let f = active-fonts(c)
  header-mark([摘　要])
  align(center, text(font: f.song, size: c.chapter-size, weight: "bold")[摘　要])
  v(18pt)
  abstract-zh
  v(12pt)
  block[#strong[关键词：]#keywords-zh.join("；")]
  pagebreak()
  header-mark([Abstract])
  align(center, text(font: f.latin, size: c.chapter-size, weight: "bold")[Abstract])
  v(18pt)
  abstract-en
  v(12pt)
  block[#strong[Key words: ]#keywords-en.join("; ")]
  pagebreak()
  header-mark(c.outline-title)
  contents(c)
  pagebreak()
  if abbreviations != [] and c.at("include-abbreviations", default: false) {
    header-mark([缩略词对照表])
    {
      set par(first-line-indent: 0pt)
      show heading: set text(font: f.song, size: c.chapter-size, weight: "bold")
      align(center, heading(level: 1, numbering: none,
        outlined: c.at("abbreviations-outlined", default: false))[缩略词对照表])
      v(18pt)
      abbreviations
    }
    pagebreak()
  }
}
