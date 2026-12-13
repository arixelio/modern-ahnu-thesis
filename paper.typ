// SPDX-License-Identifier: CC-BY-NC-SA-4.0
// Shared thesis content for both bachelor and master layouts.
#import "config.typ": config
#import "content/abstracts.typ": abstracts
#let paper = (
  options: (
    ..abstracts,
    // Pass declaration after obtaining the official text; bachelor mode omits the master declaration page.
    acknowledgements: include "content/acknowledgements.typ",
    symbols: include "content/symbols.typ",
    references: bibliography("references.bib", title: [参考文献],
      style: config.bibliography-style),
    appendices: include "content/appendices.typ",
  ),
  body: include "content/body.typ",
)
