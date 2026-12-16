// SPDX-License-Identifier: GPL-3.0-or-later
#import "/template/config.typ": configure

// Fill in your details and choose the output. Layout defaults come from the preset.
#let settings = (
  preset: "journal/journal", // Publication metadata is enabled in this preset
  title: "论文中文题目",
  title-en: "Your Thesis Title",
  author: "示例同学",
  author-en: "Shili Tongxue",
  // Journal settings for journal and journal-lite; titles and authors inherit the common fields above.
  journal: (
    // Publication details for the masthead, running headers, and citation block.
    name: "安徽师范大学学报", // Chinese journal name
    name-en: "Journal of Anhui Normal University", // English journal name
    volume: "43", // Volume number
    issue: "4", // Issue number
    year: "2025", // Publication year
    month: "7", // Publication month
    date-en: "Jul. 2025", // English publication date; keep it consistent with the year and month above.

    // Article pagination and identifiers.
    first-page: 1, // Positive starting page number; also determines odd/even running headers.
    last-page: auto, // auto calculates the final page; enter an integer to override it.
    doi: "待填写", // DOI without the doi: prefix
    article-id: "待填写", // Article identifier
    classification: "待填写", // Chinese Library Classification code
    document-code: "A", // Document type code
    citation-zh: auto, // Chinese citation block; auto derives it from the article and publication metadata.
    citation-en: auto, // English citation block; use [...] for custom content.

    // Authors, affiliations, and running headers; auto inherits the common author/title fields.
    authors: auto, // Chinese authors; use [...] for multiple authors and affiliation superscripts.
    authors-en: auto, // English authors
    affiliation: [示例大学 示例研究中心，示例城市 000000], // Chinese affiliation, city, and postal code
    affiliation-en: [Example Research Center, Example University, City 000000, China], // English affiliation
    running-title: auto, // Short running title; auto uses title.
    running-author: auto, // Running author; auto uses author.

    // First-page notes and editor credit.
    received-date: "YYYY-MM-DD", // Received date
    funding: [待填写：基金名称及项目编号。], // Funding statement in Chinese
    funding-en: [Replace with the funding agency and project number.], // Funding statement in English
    author-note: [待填写：作者简介及研究方向。], // First-author biography
    editor: "待填写", // Editor credit; an empty string hides it.
    qr-image: none, // Article QR code; none hides it. Paths start at the project root, e.g. /assets/article-qr.svg.
  ),

  font-mode: "preview", // journal preview uses Fangzheng Chinese fonts and Nimbus Roman; strict requires Times New Roman
  fonts-confirmed: false,

  // Manual column break for the current article; adjust after substantial content changes.
  layout: (journal-column-break-before: (6,)),
)

#let config = configure(settings)
