// SPDX-License-Identifier: GPL-3.0-or-later
// Public entrypoint for all dissertation presets; components follow layout responsibilities.
#import "common.typ": active-fonts, document-style, fixed-lines, contents, unnumbered, appendix, three-line-table
#import "components/dissertation/covers.typ": front-page, master-cover, master-title-page, sample-cover, sample-title-page
#import "components/dissertation/forms.typ": review-page, master-signature
#import "components/dissertation/environment.typ": master-environment
#import "components/dissertation/frontmatter.typ": bachelor-abstracts, master-frontmatter
#import "components/dissertation/body.typ": bachelor-body, master-body
#import "components/dissertation/headers.typ": chapter-header, chapter-header-ascent
#import "components/dissertation/summary.typ": master-summary

#let bachelor-thesis(c, abstract-zh: [], abstract-en: [], keywords-zh: (), keywords-en: (),
  declaration: none, acknowledgements: [], symbols: [], references: [], appendices: [], body) = {
  assert(c.heading-style in ("numeric", "chinese", "chapter-chinese"), message: "Unknown heading-style")
  let f = active-fonts(c)
  show: document-style.with(c)
  set page(paper: c.paper, margin: c.margin, header: none, footer: none)
  front-page(c)
  pagebreak()
  if c.include-forms {
    review-page(c, "本科毕业论文（设计）评定意见", ([指导教师评语], [初评成绩及意见]))
    pagebreak()
    review-page(c, "本科毕业论文（设计）评阅意见", ([评阅教师评语], [评阅成绩及意见]))
    pagebreak()
    review-page(c, "本科毕业论文（设计）综合评定", ([答辩小组意见], [学院审核意见及最终成绩]))
    pagebreak()
  }
  show: fixed-lines.with(size: c.body-size, line-height: c.body-line-height, paragraph-gap: c.paragraph-gap)
  set page(footer: context align(c.footer-align, text(font: f.at(c.body-font), size: c.footer-size, counter(page).display(c.front-numbering))))
  counter(page).update(1)
  contents(c)
  pagebreak()
  set page(footer: context align(c.footer-align, text(font: f.at(c.body-font), size: c.footer-size, counter(page).display(c.body-numbering))),
    header: if c.at("show-chapter-header", default: false) { chapter-header(c) } else { none },
    header-ascent: chapter-header-ascent(c))
  counter(page).update(1)
  show: bachelor-body.with(c)
  bachelor-abstracts(c, abstract-zh, abstract-en, keywords-zh, keywords-en)
  metadata("ahnu-body-start")
  body
  if symbols != [] and c.include-symbols { unnumbered[符号表]; symbols }
  references
  appendices
  if acknowledgements != [] { unnumbered[致谢]; acknowledgements }
}

#let master-thesis(c, abstract-zh: [], abstract-en: [], keywords-zh: (), keywords-en: (),
  declaration: none, acknowledgements: [], symbols: [], abbreviations: [], references: [], appendices: [], body) = {
  let f = active-fonts(c)
  let review = c.edition == "review"
  show: master-environment.with(c)
  set page(paper: c.paper, margin: c.margin, header: none, footer: none,
    footer-descent: c.at("footer-descent", default: 30%))
  let sample = c.at("cover-layout", default: "standard") == "sample-2024"
  if sample { sample-cover(c) } else { master-cover(c) }
  pagebreak()
  if sample { sample-title-page(c) } else { master-title-page(c) }
  pagebreak()
  if not review {
    if c.at("show-signature-page", default: true) {
      master-signature(c)
      pagebreak()
    }
    if declaration != none or c.show-statement-placeholder {
      align(center, text(font: f.song, size: 18pt, weight: "bold")[声明与授权材料])
      v(20pt)
      if declaration != none { declaration } else {
        [Insert the official university declaration and authorization text here. The 2025 style attachment has not been reviewed, so this example supplies no substitute declaration. Obtain the official text and verify the page position and signature area.]
      }
      pagebreak()
    }
  }
  set page(numbering: c.front-numbering,
    header: if c.at("show-chapter-header", default: false) { chapter-header(c) } else { none },
    header-ascent: chapter-header-ascent(c),
    footer: context align(c.footer-align, text(size: c.footer-size, counter(page).display(c.front-numbering))))
  counter(page).update(1)
  master-frontmatter(c, abstract-zh, abstract-en, keywords-zh, keywords-en, abbreviations)
  counter(page).update(1)
  set page(numbering: c.body-numbering,
    footer: context align(c.footer-align, text(size: c.footer-size, counter(page).display(c.body-numbering))))
  show: master-body.with(c)
  metadata("ahnu-body-start")
  body
  if not review and acknowledgements != [] and c.at("include-acknowledgements", default: true) {
    heading(level: 1, numbering: none)[致谢]
    acknowledgements
  }
  if symbols != [] and c.include-symbols {
    heading(level: 1, numbering: none)[符号表]
    symbols
  }
  for (title, kind) in (([插图表], image), ([表格清单], table)) {
    context {
      let target = figure.where(kind: kind)
      if c.at("include-object-lists", default: true) and query(target).len() > 0 {
        heading(level: 1, numbering: none, title)
        outline(target: target, title: none)
      }
    }
  }
  references
  appendices
}


#let dissertation(c, abbreviations: [], ..args) = {
  assert(c.degree in ("bachelor", "master"), message: "Unknown degree")
  assert(c.output == "thesis", message: "Use the summary interface for the extended abstract")
  assert(c.degree != "bachelor" or c.edition == "final", message: "Anonymous review output is not supported for bachelor theses")
  let render = if c.degree == "master" { master-thesis } else { bachelor-thesis }
  if c.degree == "master" { render(c, abbreviations: abbreviations, ..args) }
  else { render(c, ..args) }
}

#let summary(c, body) = {
  assert(c.degree == "master", message: "The summary output is available for master theses only")
  master-summary(c, body)
}
