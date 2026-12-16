// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, cover-school-name, document-style, fixed-lines, heading-number, contents, unnumbered
#import "environment.typ": master-environment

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
