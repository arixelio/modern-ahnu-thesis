// SPDX-License-Identifier: GPL-3.0-or-later
#import "config.typ": config
#import "template/thesis.typ": thesis, summary
#import "paper.typ": paper
#if config.output == "summary" {
  summary(config, include "content/summary.typ")
} else {
  thesis(config, ..paper.options, paper.body)
}
