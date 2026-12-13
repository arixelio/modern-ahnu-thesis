// SPDX-License-Identifier: GPL-3.0-or-later
#import "bachelor.typ": bachelor-thesis
#import "master.typ": master-thesis, master-summary

#let thesis(c, ..args) = {
  assert(c.degree in ("bachelor", "master"), message: "Unknown degree")
  assert(c.output == "thesis", message: "Use the summary interface for the extended abstract")
  assert(c.degree != "bachelor" or c.edition == "final", message: "Anonymous review output is not supported for bachelor theses")
  let render = if c.degree == "master" { master-thesis } else { bachelor-thesis }
  render(c, ..args)
}

#let summary(c, body) = {
  assert(c.degree == "master", message: "The summary output is available for master theses only")
  master-summary(c, body)
}
