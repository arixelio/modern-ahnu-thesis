// SPDX-License-Identifier: GPL-3.0-or-later
#import "config.typ": config
#import "template/dissertation.typ": dissertation, summary
#import "template/journal.typ": journal
#import "content/abstracts.typ": abstracts

#if config.kind == "journal" {
  journal(config, ..abstracts,
    references: bibliography("references.bib", title: [参考文献：], style: config.bibliography-style),
    include "content/body.typ",
  )
} else if config.output == "summary" {
  summary(config, include "content/summary.typ")
} else {
  dissertation(config,
    ..abstracts,
    // Add declaration: [...] here after obtaining the official university text.
    acknowledgements: include "content/acknowledgements.typ",
    symbols: include "content/symbols.typ",
    abbreviations: include "content/abbreviations.typ",
    references: bibliography("references.bib", title: config.at("bibliography-title", default: "参考文献"),
      style: config.bibliography-style),
    appendices: include "content/appendices.typ",
    include "content/body.typ",
  )
}
