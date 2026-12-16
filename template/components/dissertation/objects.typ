// SPDX-License-Identifier: GPL-3.0-or-later
// Shared figure, table, and equation numbering with cross-chapter references. Appendices may override numbering locally.
#let numbered-objects(mode, body, separator: ".") = {
  assert(mode in ("chapter", "continuous"), message: "Unknown object-numbering")
  show heading: it => {
    if it.level == 1 and it.numbering != none and mode == "chapter" {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  let object-number(n) = context {
    if mode == "chapter" { str(counter(heading).get().first()) + separator + str(n) }
    else { str(n) }
  }
  set figure(numbering: object-number)
  let equation-number(n) = [(#object-number(n))]
  set math.equation(numbering: equation-number)
  // Lists must use the chapter number at the target location, just like references in the main text.
  show outline.entry: it => {
    let target = it.element
    if target.func() == figure and target.numbering == object-number and mode == "chapter" {
      let loc = target.location()
      let number = str(counter(heading).at(loc).first()) + separator + str(target.counter.at(loc).first())
      link(loc, block(above: 5pt, below: 5pt, grid(
        columns: (1fr, auto), column-gutter: 10pt,
        [#target.supplement #number　#target.caption.body],
        str(counter(page).at(loc).first()),
      )))
    } else { it }
  }
  show ref: it => {
    let target = it.element
    if target != none and it.form == "normal" and mode == "chapter" and (
      (target.func() == figure and target.numbering == object-number) or
      (target.func() == math.equation and target.numbering == equation-number)
    ) {
      let loc = target.location()
      let chapter = counter(heading).at(loc).first()
      let is-figure = target.func() == figure
      let seq = if is-figure { target.counter.at(loc).first() } else { counter(math.equation).at(loc).first() }
      let num = str(chapter) + separator + str(seq)
      let supplement = if it.supplement == auto { target.supplement } else { it.supplement }
      link(loc, supplement + [ ] + if is-figure { num } else { "(" + num + ")" })
    } else { it }
  }
  body
}
