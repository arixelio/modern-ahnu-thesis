// SPDX-License-Identifier: GPL-3.0-or-later
#import "config.typ": config
#import "template/thesis.typ": thesis, summary
#import "thesis/content/abstracts.typ": abstracts

#if config.output == "summary" {
  summary(config, include "thesis/content/summary.typ")
} else {
  thesis(config,
    ..abstracts,
    // Add declaration: [...] here after obtaining the official university text.
    acknowledgements: include "thesis/content/acknowledgements.typ",
    symbols: include "thesis/content/symbols.typ",
    references: bibliography("thesis/references.bib", title: [参考文献],
      style: config.bibliography-style),
    appendices: include "thesis/content/appendices.typ",
    include "thesis/content/body.typ",
  )
}
