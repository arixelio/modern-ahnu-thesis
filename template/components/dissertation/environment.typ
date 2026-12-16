// SPDX-License-Identifier: GPL-3.0-or-later
#import "../../common.typ": active-fonts, cover-school-name, document-style, fixed-lines, heading-number, contents, unnumbered

#let master-environment(c, body) = {
  show: document-style.with(c)
  show: fixed-lines.with(size: c.body-size, line-height: c.body-line-height, paragraph-gap: c.paragraph-gap)
  body
}
