// SPDX-License-Identifier: GPL-3.0-or-later

// Defaults contain no fictional identities or publication details.
#let controls = (
  preset: "dissertation/bachelor", degree: auto, heading-style: auto,
  edition: "final", output: auto, font-mode: "preview", fonts-confirmed: false, layout: (:),
)

#let metadata-defaults(kind) = if kind == "journal" {
  (
    title: "", title-en: "", author: "", author-en: "",
    journal: (
      name: "", name-en: "", volume: "", issue: "", year: "", month: "", date-en: "",
      first-page: 1, last-page: auto, doi: "", article-id: "", classification: "", document-code: "A",
      citation-zh: auto, citation-en: auto, authors: auto, authors-en: auto,
      affiliation: [], affiliation-en: [], running-title: auto, running-author: auto,
      received-date: "", funding: [], funding-en: [], author-note: [], editor: "", qr-image: none,
    ),
  )
} else {
  (
    title: "", title-en: "", author: "", author-en: "", student-id: "",
    college: "", college-en: "", major: "", degree-name: auto,
    supervisor: "", supervisor-title: "", date: "", word-count: "",
    discipline: "", direction: "", classification: "", submission-date: auto,
    completion-date: auto, award-date: "", committee: (),
  )
}

#let require-fields(values, fields, prefix: "") = {
  for key in fields {
    let value = values.at(key, default: none)
    assert(value != none and value != auto and value != [] and value != ""
      and (type(value) != str or value.trim() != ""),
      message: "Missing required field for the active preset/output: " + prefix + key)
    assert(type(value) == str or type(value) == content,
      message: prefix + key + " must be text or Typst content")
  }
}

#let validate-metadata(c) = {
  require-fields(c, ("title",))
  if c.kind == "journal" {
    let j = c.journal
    require-fields(c, ("author",))
    require-fields(j, ("affiliation",), prefix: "journal.")
    assert(type(j.first-page) == int and j.first-page > 0,
      message: "journal.first-page must be a positive integer")
    assert(j.last-page == auto or (type(j.last-page) == int and j.last-page >= j.first-page),
      message: "journal.last-page must be auto or an integer at least journal.first-page")
    let english = c.english-placement != "none"
    if english {
      require-fields(c, ("title-en",))
      if j.authors-en == auto { require-fields(c, ("author-en",)) }
      require-fields(j, ("affiliation-en",), prefix: "journal.")
    }
    let masthead = c.at("journal-header-mode", default: "journal") == "journal"
    let metadata = c.at("show-journal-metadata", default: true)
    if masthead or (metadata and (j.citation-zh == auto or j.citation-en == auto)) {
      require-fields(j, ("year", "volume", "issue"), prefix: "journal.")
    }
    if masthead {
      require-fields(j, ("name", "name-en", "month", "date-en"), prefix: "journal.")
    }
    if metadata {
      require-fields(j, ("doi", "article-id", "classification", "document-code"), prefix: "journal.")
      if j.citation-zh == auto { require-fields(j, ("name",), prefix: "journal.") }
      if j.citation-en == auto {
        require-fields(c, ("title-en",))
        if j.authors-en == auto { require-fields(c, ("author-en",)) }
        require-fields(j, ("name-en",), prefix: "journal.")
      }
    }
    if c.show-first-notes { require-fields(j, ("received-date", "author-note"), prefix: "journal.") }
  } else {
    if c.edition == "final" { require-fields(c, ("author",)) }
    if c.output == "summary" {
      if c.edition == "final" { require-fields(c, ("college",)) }
    } else if c.degree == "bachelor" {
      require-fields(c, ("title-en", "author-en", "student-id", "college", "college-en", "major",
        "supervisor", "supervisor-title", "word-count", "date"))
    } else {
      require-fields(c, ("title-en", "major", "direction", "classification", "submission-date", "completion-date"))
      if c.at("cover-layout", default: "standard") == "standard" {
        require-fields(c, ("college", "discipline"))
      }
      if c.edition == "final" {
        require-fields(c, ("supervisor", "supervisor-title", "award-date"))
        if c.at("cover-layout", default: "standard") == "standard" { require-fields(c, ("student-id", "author-en")) }
      }
    }
  }
}
