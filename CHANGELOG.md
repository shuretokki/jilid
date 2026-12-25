# Changelog

All notable changes to jilid are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 0.3.1 (2026-12-25)

### Features

- add an optional divider page before appendices (#49)
- add new logo and a made-up sample university (#51)
- print what a preset sets and locks (#52)
- point to presets in starter template (#53)
- warn when a newer preset replaces one (#54)
- add Universitas Sriwijaya 2013 (#55)
- move appendix titles and set space between titles in a row (#57)
- add Universitas dr. Soebandi FIKES 2024 (#58)
- draw table lines only around a header row (#59)

## 0.3.0 (2026-12-24)

### Breaking Changes

- edit covers through named blocks (#23)
- group text and heading options by what they affect (#24)
- group page number, table, footer and outline options (#25)

#### Options are grouped by what they change on a page

Each group holds every setting for one thing, including its printed words. Replaced 0.2 options stop with one error that lists each replacement.

- `cover` has one block per argument, and `cover.order` sets page order.
- `chapter`, `section`, `subsection`, `subsubsection`, and `appendix` replace `headings`, `numbering`, and their labels.
- `page-numbers`, `table`, `figure`, `caption`, `link`, `list`, and `references` replace settings from `typography`, `paragraph`, and `footer`.
- `labels` and `include-cover` are gone. Set words in their own group, and hide a cover with `cover: none`.

Some default looks change too:

- Covers have more space between blocks. Lecturer names are bold. Cover detail values print in bold capitals, and their labels in regular weight.
- Cover IDs print without NIP or NIM. Bring them back with `lecturers: (id-label: auto)` and `students: (id-label: auto)` inside `cover`.
- Footer text and page number share one row when there is room.
- A cover taller than one page stops with an error.

See "Migrating from 0.2" in `README.md` for every replaced name.

### Features

- load university presets with user overrides (#22)
- add spacing, line and position options for campus guides (#32)
- loosen cover spacing and tidy the default footer (#33)
- add preset for Unmul FKIP 2025 (#34)
- add right-hand chapters, footnote size and minimum list items (#36)
- add preset for IAIN Curup 2023 (#37)
- list every replaced option in one error (#42)

### Fixes

- number a bibliography's first page like a chapter opening (#35)
- handle typed cover labels, untitled bibliographies and blank pages (#38)
- number each appendix opening like a chapter opening (#41)

## 0.2.0 (2026-10-06)

This release changes how you write front matter and appendices, and it changes some default
looks. See [Migrating from 0.1](https://github.com/shuretokki/jilid/blob/v0.2.0/README.md#migrating-from-01)
to update a document.

### Added

- `frontmatter(label:)` lets you refer to a front matter page with `@`. The reference shows the
  title and the page, such as "Abstrak (halaman ii)".
- `appendix(label:)` lets you refer to an appendix with `@`, such as "Lampiran 1".
- `cover.institution-order` sets the order of the university, faculty, department, program and
  year lines on the cover. A key that you leave out hides its line.
- `cover.institution-render` lets you draw the institution block yourself.
- `outlines.toc-indent` sets where titles start in DAFTAR ISI. By default, the chapter titles line
  up, and each sub-chapter starts under the title of its chapter. A length such as `1cm` moves each
  lower level by that length instead.
- `outlines.align-titles` lines up the titles in Daftar Gambar, Tabel, Kode and Lampiran, so
  "Gambar 4.9" and "Gambar 4.10" start their titles at the same place.
- `typography.url` sets the style of web links. Links use the code font by default.
- The editor hover shows a summary, every parameter and an example for each jilid function.
- The template is a short guided report. Each section says what to write there, and the template
  shows a citation, an equation, a flowchart, a table, code and two appendices.

### Changed

- `appendices[..]` is now `appendix(title: [..])[..]`, with one call for each appendix.
- `frontmatter` takes the page title as `title:`. It no longer takes `numbering`, `start-page` or
  `outlined`.
- A `=` heading inside `frontmatter` or `appendix` stops with an error. Use `title:` for the page
  title and `==` for the headings inside.
- Headings inside an appendix have no number.
- If you call `appendices` or give `frontmatter` a removed argument, jilid stops with an error that
  tells you what changed.
- `margin` is `"digital"` by default, with 1 inch on all sides. Use `margin: "print"` for the
  wider left margin.
- Lecturer names on the cover are plain by default.

### Fixed

- A `=` heading inside `frontmatter` no longer makes the first chapter BAB II.

## 0.1.0 (2026-10-01)

### Added

- First release: a cover, front matter, the lists of contents, figures, tables and code, chapters,
  a bibliography and appendices for reports, proposals and theses at Indonesian universities.
