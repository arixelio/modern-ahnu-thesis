// SPDX-License-Identifier: GPL-3.0-or-later
#import "template/config.typ": configure

// Fill in your details and choose the output. Layout defaults come from the preset.
#let settings = (
  preset: "journal", // bachelor, master, master-2024, life-sciences, journal, or a custom JSON path
  degree: auto, // auto follows the preset; or select bachelor/master with preset set to auto
  heading-style: auto, // auto uses the preset default; numeric uses digits; chinese uses Chinese heading levels
  edition: "final", // final for submission; review for anonymous master review only
  output: auto, // auto selects thesis/article; summary is the master's B5 extended abstract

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
  date: "2027年5月", // 学位论文封面日期；期刊出版日期在下方journal的year/month中设置
  word-count: "Enter the word count required by the university",

  discipline: "示例学科",
  direction: "示例研究方向",
  classification: "To-Do",
  submission-date: auto,
  completion-date: auto,
  award-date: "To-Do",
  committee: (), // (name: "", title: "", affiliation: "")

  // 期刊配置（preset: "journal"）。题目与作者默认复用上方通用字段。
  journal: (
    // 刊名、卷期与出版日期：用于首页刊头、续页页眉和引用格式。
    name: "安徽师范大学学报", // 中文刊名
    name-en: "Journal of Anhui Normal University", // 英文刊名
    volume: "43", // 卷号，例如第43卷
    issue: "4", // 期号，例如第4期
    year: "2025", // 出版年份
    month: "7", // 出版月份
    date-en: "Jul. 2025", // 英文出版日期，与上方年份、月份保持一致

    // 文章页码与标识。
    first-page: 1, // 刊物中的起始页码，正整数；同时决定奇偶页眉
    last-page: auto, // auto自动计算末页；也可填写已确定的末页码
    doi: "待填写", // DOI，不含doi:前缀
    article-id: "待填写", // 文章编号
    classification: "待填写", // 中图分类号
    document-code: "A", // 文献标志码
    citation-zh: auto, // 首页中文引用格式；auto根据题目、作者及卷期页码生成
    citation-en: auto, // 首页英文引用格式；也可改为[...]自定义内容

    // 作者、单位与页眉；auto沿用上方author/title等通用字段。
    authors: auto, // 中文作者，可用[...]填写多位作者及单位上标
    authors-en: auto, // 英文作者
    affiliation: [示例大学 示例研究中心，示例城市 000000], // 中文单位、城市和邮编
    affiliation-en: [Example Research Center, Example University, City 000000, China], // 英文单位
    running-title: auto, // 页眉短篇名，auto使用title
    running-author: auto, // 页眉作者，auto使用author

    // 首页底部注释与文末编辑信息。
    received-date: "YYYY-MM-DD", // 收稿日期
    funding: [待填写：基金名称及项目编号。], // 中文基金项目
    funding-en: [Replace with the funding agency and project number.], // 英文基金项目
    author-note: [待填写：作者简介及研究方向。], // 第一作者简介
    editor: "待填写", // 责任编辑，空字符串可隐藏
    qr-image: none, // 文章二维码；none不显示，也可填根目录起算的路径，如/assets/article-qr.svg
  ),

  font-mode: "preview", // journal preview uses Fangzheng Chinese fonts and Nimbus Roman; strict requires Times New Roman
  fonts-confirmed: false,

  layout: (:),
)

#let config = configure(settings)
