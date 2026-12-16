// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, fixed-lines
#import "authors.typ": journal-author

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
