// SPDX-License-Identifier: GPL-3.0-or-later
#import "/template/config.typ": configure

// Fill in your details and choose the output. Layout defaults come from the preset.
#let settings = (
  preset: "dissertation/master", // Select a dissertation preset or a custom JSON path
  degree: auto, // auto follows the preset; or select bachelor/master with preset set to auto
  heading-style: auto, // auto uses the preset default; numeric uses digits; chinese uses Chinese heading levels
  edition: "final", // final for submission; review for anonymous master review only
  output: auto, // auto selects the dissertation; summary is the master's B5 extended abstract

  title: "论文中文题目",
  title-en: "Your Thesis Title",
  author: "示例同学",
  author-en: "Shili Tongxue",
  student-id: "26000000000",
  college: "示例学院",
  college-en: "Example School",
  major: "示例专业", // Enter the major from your program; it is not inferred from the college or degree
  degree-name: auto, // auto displays the degree level only; enter your exact degree title if needed
  supervisor: "示例教师",
  supervisor-title: "副教授",
  date: "2027年5月", // Cover date; submission-date and completion-date inherit this value.
  word-count: "Enter the word count required by the university",

  discipline: "示例学科",
  direction: "示例研究方向",
  classification: "To-Do",
  submission-date: auto,
  completion-date: auto,
  award-date: "To-Do",
  committee: (), // (name: "", title: "", affiliation: "")

  font-mode: "preview", // Preview uses substitute fonts; strict requires the configured submission fonts
  fonts-confirmed: false,

  layout: (:),
)

#let config = configure(settings)
