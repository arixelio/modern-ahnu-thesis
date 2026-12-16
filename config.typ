// SPDX-License-Identifier: GPL-3.0-or-later
#import "template/config.typ": configure

// Only the active manuscript belongs here. See docs/journal/ and docs/dissertation/ for examples.
#let settings = (
  preset: "journal/journal-lite",
  title: "论文中文题目",
  title-en: "Your Thesis Title",
  author: "示例同学",
  author-en: "Shili Tongxue",
  journal: (
    affiliation: [示例大学 示例研究中心，示例城市 000000],
    affiliation-en: [Example Research Center, Example University, City 000000, China],
  ),

  // Adjust this manuscript's column break after substantial content changes.
  layout: (journal-column-break-before: (6,)),
)

#let config = configure(settings)
