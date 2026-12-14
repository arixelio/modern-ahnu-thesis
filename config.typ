// SPDX-License-Identifier: GPL-3.0-or-later
#import "template/config.typ": configure

// Fill in your details and choose the output. Layout defaults come from the preset.
#let settings = (
  preset: "master", // bachelor (default), master, life-sciences, or a custom JSON path
  degree: auto, // auto follows the preset; or select bachelor/master with preset set to auto
  heading-style: auto, // auto uses the preset default; numeric uses digits; chinese uses Chinese heading levels
  edition: "final", // final for submission; review for anonymous master review only
  output: "thesis", // thesis for the full thesis; summary for the master B5 extended abstract only

  title: "论文中文题目（待填写）",
  title-en: "Your Thesis Title",
  author: "示例同学",
  author-en: "Shili Tongxue",
  student-id: "2023000000",
  college: "示例学院",
  college-en: "Example School",
  major: "示例专业", // Enter the major from your program; it is not inferred from the college or degree
  degree-name: auto, // auto displays the degree level only; enter your exact degree title if needed
  supervisor: "示例教师",
  supervisor-title: "副教授",
  date: "2027年5月", // Default date for the cover and master submission/completion fields
  word-count: "Enter the word count required by the university",

  discipline: "示例学科",
  direction: "示例研究方向",
  classification: "To be assigned by the library",
  submission-date: auto,
  completion-date: auto,
  award-date: "To be completed by the university",
  committee: (), // (name: "", title: "", affiliation: "")

  font-mode: "preview", // preview uses open fonts; strict verifies the required fonts
  fonts-confirmed: false,

  layout: (:),
)

#let config = configure(settings)
