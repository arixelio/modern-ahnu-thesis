// SPDX-License-Identifier: GPL-3.0-or-later

#let journal-author(c, english: false) = {
  let value = if english { c.journal.authors-en } else { c.journal.authors }
  if value == auto { if english { c.author-en } else { c.author } } else { value }
}
