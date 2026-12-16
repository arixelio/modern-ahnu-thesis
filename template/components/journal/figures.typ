// SPDX-License-Identifier: GPL-3.0-or-later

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
