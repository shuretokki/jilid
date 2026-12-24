# jilid

A Typst template for Indonesian university reports.

Preview the [example report](docs/example.pdf).

## Table of Contents

- [Install](#install)
- [Usage](#usage)
- [Fonts](#fonts)
- [Packages used](#packages-used)
- [Document structure](#document-structure)
- [Configuration](#configuration)
- [Functions](#functions)
- [Migrating from 0.2](#migrating-from-02)
- [Migrating from 0.1](#migrating-from-01)
- [Contributing](#contributing)
- [License](#license)

## Install

You can use this template in the Typst web app by clicking "Start from
template" on the dashboard and searching for `jilid`.

From the CLI, create a project with:

```sh
typst init @preview/jilid
```

Typst creates a directory with the starter files.

## Usage

New projects include a sample show rule that calls `jilid`. In an existing
project, add the following show rule to the top of your file.

```typ
#import "@preview/jilid:0.2.0": jilid, frontmatter, appendix

#show: jilid.with(
  title: [Judul Laporan],
  kind: [Laporan Kerja Praktik],
  course: "Nama Mata Kuliah",
  lecturers: (name: "Nama Dosen, S.Kom., M.Kom.", id: "10000000000000000"),
  students: (
    (name: "Nama Mahasiswa", id: "1000000001"),
  ),
  program: "Teknik Informatika",
  faculty: "Teknik",
  university: "Universitas Negeri",
  year: "2026",
  bibliography: bibliography("refs.bib", style: "apa"),
  // logo: image("logo.png"),
  // cover-details: (([Mitra], [Nama Mitra]),),
  // text: (font: "Times New Roman"),
  // margin: "print",
  // numbering: (position: "top"),
)

#frontmatter(title: [Kata Pengantar])[ ... ]

= Pendahuluan
...

#appendix(title: [Data Pengujian])[ ... ]
```

## Fonts

Typst bundles Libertinus Serif, the default body font. Most campus guidelines
ask for Times New Roman. Install it locally or upload the font files to your
web app project. Then set the font as shown below.

```typ
#show: jilid.with(text: (font: "Times New Roman"))
```

## Packages used

- [zebraw](https://typst.app/universe/package/zebraw): code blocks with
  line numbers (turn off with `code: (zebraw: false)`). Jilid re-exports
  the full API through `#import "@preview/jilid:0.2.0": zebraw`.

## Document structure

jilid displays your document in this order:

1. Cover, when `title` is set
2. Front matter, from `#frontmatter(title: [..])[..]`
3. Daftar Isi, then Daftar Tabel, Gambar, Kode and Lampiran when the
   document has any
4. Chapters, from `= Heading`
5. Bibliography, from the `bibliography` option
6. Appendices, from `#appendix(title: [..])[..]`

## Configuration

This template exports the `jilid` function with the named arguments
below. It also takes a single positional argument: the body of your
document, which `#show: jilid.with(..)` passes for you.

Option groups such as `cover` or `footer` take a dictionary, and only the
keys you give change, e.g. `footer: (left: [Laporan Akhir])`.

### Document information

- `title`\
  type: [content] or [str]\
  default: `""`\
  description: Document title, on the cover and in the PDF metadata.

- `kind`\
  type: [content] or `none`\
  default: `none`\
  description: Document kind on the cover, e.g. `[Laporan Praktikum]`.

- `subtitle`\
  type: [content] or [str]\
  default: `""`\
  description: Second title line on the cover.

- `cover-details`\
  type: [array]\
  default: `()`\
  description: Extra `(label, value)` rows under the title, e.g. `(([Mitra Kolaborator:], [Nama Mitra]),)`.

- `course`\
  type: [content] or [str]\
  default: `""`\
  description: Course name, after "Mata Kuliah :".

- `lecturers`\
  type: [dictionary] or [array]\
  default: `()`\
  description: One `(name: .., id: ..)` dictionary or an array of them. `id` is optional.

- `students`\
  type: [dictionary] or [array]\
  default: `()`\
  description: One `(name: .., id: ..)` dictionary or an array of them. `id` is optional, and `name` may be content.

- `program`, `department`, `faculty`\
  type: [content] or [str]\
  default: `""`\
  description: Start each line with its cover label, e.g. `faculty: "Teknik"` gives "FAKULTAS TEKNIK". Jilid adds a prefix only when your value lacks it.

- `university`, `year`\
  type: [content] or [str]\
  default: `""`\
  description: Bottom of the cover.

- `logo`\
  type: [content] or `none`\
  default: `none`\
  description: The logo on the cover, e.g. `image("logo.png")`.

- `bibliography`\
  type: [content] or `none`\
  default: `none`\
  description: The result of a call to the [bibliography function][bibliography-fn], e.g. `bibliography("refs.bib", style: "apa")`.

- `lang`\
  type: [str]\
  default: `"id"`\
  description: `"id"` or `"en"`. For other languages, set each word named in Jilid's error message.

- `paper`\
  type: [str]\
  default: `"a4"`\
  description: A [paper size string].

- `margin`\
  type: [str], [length], [dictionary] or [auto]\
  default: `"digital"`\
  description: `"print"` has 4 cm on the left and 3 cm elsewhere, for bound copies. `"digital"` has 1 inch all round. Any [page margin] value also works.

- `include-cover`\
  type: [bool] or [auto]\
  default: `auto`\
  description: `auto` shows the cover when `title` is set.

### Select a preset

- `preset` defaults to `none`. Pass a bundled name or a local dictionary.
  This release has an empty bundled registry.
- `unlock` defaults to `()`. To change a locked option, list its path in
  `unlock`, such as `unlock: ("paper",)`. Each path must match a preset lock.

A bundled name has a four-digit guide year, as in `example-ft-2025`. A name
without its year picks its newest year in your installed Jilid version. Use
a full name for final documents because upgrades can add newer guides.

Jilid starts with its defaults, applies your preset, then applies arguments
you pass. Option groups and labels merge by key. Explicit defaults such as
`margin: "digital"` still override preset values. Use `margin: auto` for
Typst's automatic margin. `university` and `faculty` supply cover text.
A group dictionary equal to its full default leaves preset values in place.
To override a preset setting, pass only that setting in its group.

#### Use a local preset

Save a dictionary as `layout.typ`. For example, this preset sets A4 paper
and a chapter title size of 14 pt.

```typ
#let preset = (
  meta: (
    name: "my-layout",
    guide-url: none,
    guide-year: none,
    contributor: "Your name",
    min-version: "0.2.0",
  ),
  options: (paper: "a4", chapter: (size: 14pt)),
  locks: (:),
)
```

Import this dictionary in your report and pass it to `jilid`.

```typ
#import "@preview/jilid:0.2.0": jilid
#import "layout.typ": preset

#show: jilid.with(preset: preset)

= Pendahuluan
```

Jilid treats local presets as unofficial. Use `meta.min-version` to specify
which Jilid version your preset requires. Presets can set `lang`, `paper`,
`margin`, `university`, `faculty`, `labels`, and any option group. Set report
details such as `title`, `students`, or `logo` in your report.

To lock a setting, set its value in `options` and add its path to `locks`.
For example, use `"chapter.size": (reason: "Chapter titles use 14 pt", page: 11)`.
Jilid reports this reason and guide page if an override changes that value.

### `cover`

- `order`\
  Sets page order and replaces this default array.
  `("title", "kind", "subtitle", "cover-details", "logo", "course", "lecturers", "students", "university", "faculty", "department", "program", "year")`
  Omit a name to hide its block. Insert content such as `[Group 3]` between names to print it there.
  Jilid skips empty blocks. A detail row with one empty side prints its other side.
- `title`, `subtitle`\
  Default to 18 pt, bold, and uppercase.
- `kind`, `cover-details`\
  Default to 14 pt, bold, and uppercase for their values.
- `logo`\
  Accepts `width`, which defaults to `8cm`. An image with its own width keeps that width.
- `course`\
  Prints its value in bold and accepts `label`.
- `lecturers`\
  Prints names in bold and accepts `label`, `id-label`, and `id-pos`.
  `id-pos` defaults to `"below"`. Set it to `"right"` for IDs beside names.
- `students`\
  Prints names in regular weight and accepts `label`, `id-label`, `id-pos`, and `columns`.
  `id-pos` defaults to `"right"`. Set it to `"below"` for IDs under names.
  `columns: auto` tries one, two, and three columns in order. Set a positive integer to select a column count.
- `university`, `year`\
  Print in bold capitals.
- `faculty`, `department`, `program`\
  Print in bold capitals and accept `label` as a prefix that takes their style.
- `render`\
  Defaults to `auto`. To draw your own cover, provide a function that takes one dictionary.
  Its keys match `jilid`'s cover data arguments, including `cover-details`.
  Institution values are raw, and people are arrays of dictionaries. Your function controls styling, order, and labels.

Every block accepts `above`, which defaults to `auto`. With `auto`, your first visible block
starts 2 cm below its top margin. Titles, logo, people, and institution each form a group.
Consecutive blocks in a group use small gaps. A change of group takes one share of remaining height,
with a minimum of 0.5 cm. Own content follows its previous block's group.
Set a length such as `3mm` for fixed space or a fraction such as `2fr` for a weighted share.

Every text block accepts [`text`][text] settings such as `size`, `weight`, `fill`, and `tracking`,
plus `upper` and `underline`. Text without a listed size inherits your document text size.
Other labels and IDs follow their block's size and use regular weight. To style a label, pass styled content.

Set `label` or `id-label` to `auto` for built-in wording, `none` to hide it, or your own text or content.
Indonesian defaults include “Mata Kuliah :”, “Dosen Pengampu :”, “Disusun oleh :”,
“FAKULTAS”, “JURUSAN”, and “PROGRAM STUDI”. English uses “Course :”, “Lecturer :”,
“Prepared by :”, “FACULTY OF”, “DEPARTMENT OF”, and “STUDY PROGRAM OF”. Both use “NIP”
for lecturer IDs and “NIM” for student IDs. For another language, supply each visible cover label.

When a cover is too tall, Jilid reports its excess height. Reduce block sizes, logo width,
or `above` gaps, or increase student columns.

In your show rule, set `cover` to move your kind above your title and style individual blocks.

```typ
#show: jilid.with(
  title: [Judul Laporan],
  kind: [Laporan],
  students: (name: "Nama Mahasiswa"),
  // logo: image("logo.png"),
  cover: (
    order: ("kind", "title", "logo", "students"),
    title: (size: 14pt),
    logo: (width: 5cm),
    students: (label: [Oleh], columns: 1),
  ),
)
```

### `typography`

- `table-size`\
  type: [length]\
  default: `10pt`\
  description: Text size inside tables.

### `text`

- `font`\
  Body font or an array of fonts to try in order. `auto` uses Typst's default font.
- `size`\
  Body text size, `12pt` by default.

Groups that style text accept extra named [`text`][text] settings such as `tracking` and `style`.

### `paragraph`

- `justify`\
  type: [bool]\
  default: `true`\
  description: Justify paragraphs.

- `indent`\
  type: [length]\
  default: `0.63cm`\
  description: First-line indent.

- `leading`\
  type: [length]\
  default: `0.575em`\
  description: Space between lines.

- `spacing`\
  type: [length]\
  default: `1.15em`\
  description: Space between paragraphs.

### `list`

- `indent`\
  type: [length]\
  default: `0cm`\
  description: Space before numbered and bullet markers.

- `marker-width`\
  type: [length]\
  default: `0.75cm`\
  description: Marker column width. List text starts after this column.

### `numbering`

- `front`\
  type: [str]\
  default: `"i"`\
  description: Page number style before the first chapter.

- `back`\
  type: [str]\
  default: `"body"`\
  description: Appendix page numbers. `"body"` continues the chapter page numbers, `"front"` continues the front matter ones.

- `position`\
  type: [str]\
  default: `"bottom"`\
  description: `"top"` puts chapter and appendix page numbers at the top right, except on pages that open a chapter. Front matter stays at the bottom.

### `chapter`

- `label`\
  Defaults to `auto` (BAB or CHAPTER). Pass `none` to hide this word.
- `numbering`\
  Defaults to `"I"`. Use `"1"` for BAB 1 or `none` to omit its number and label.
- `size`, `weight`, `upper`\
  Defaults to `(size: 12pt, weight: "bold", upper: true)`. Uppercase also applies to contents titles.
- `above`, `below`\
  Space around titles, `24pt` above and `18pt` below by default.
- `page-break`\
  Defaults to `true`. Set `false` to let a chapter start on an existing page.

Use `chapter: (label: "BAGIAN", numbering: "1", size: 14pt)` for BAGIAN 1 above your title.

### `section`

- `label`\
  Reference word for level 2 and deeper. `auto` uses Bagian or Section. Use `none` for a reference with only its number.
- `numbering`\
  Defaults to `"1.1."`. A pattern with one counting symbol uses only this level's number, as in `"A."`.
  A pattern with several counting symbols includes parent levels. A function gets all level numbers as positional arguments.
  Use `none` to omit this level's number.
  References leave out a closing full stop, as in Bagian 1.2.
- `size`, `weight`, `upper`\
  Defaults to `(size: 12pt, weight: "bold", upper: false)`.
- `above`, `below`, `indent`\
  Defaults to `(above: 24pt, below: 18pt, indent: 0cm)`.

### `subsection`

- `numbering`\
  Defaults to `"1.1.1."`. Use `"1."` for independent subsection numbers.
- `size`, `weight`, `upper`\
  Defaults to `(size: 12pt, weight: "bold", upper: false)`.
- `above`, `below`, `indent`\
  Defaults to `(above: 14pt, below: 18pt, indent: 0cm)`.

### `subsubsection`

- `numbering`\
  Defaults to `"1.1.1.1."`. This group styles level 4 and deeper.
- `size`, `weight`, `upper`\
  Defaults to `(size: 12pt, weight: "bold", upper: false)`.
- `above`, `below`, `indent`\
  Defaults to `(above: 12pt, below: 18pt, indent: 0cm)`.

### `appendix`

- `label`, `short-label`, `group-title`\
  Default to `auto`. Indonesian uses Lampiran, L, and LAMPIRAN-LAMPIRAN. English uses Appendix, A, and APPENDICES.
  Your own content replaces each word. `none` hides that word.
- `numbering`\
  Defaults to `"1"`. Use `"A"` for lettered appendices.
- `show-number`\
  Defaults to `true`. Use `false` to hide number prefixes in appendix titles and lists. References retain their numbers.
- `weight`, `upper`\
  Defaults to `(weight: "regular", upper: false)` for appendix titles.

### `caption`

- `size`, `gap`\
  Defaults to `(size: 10pt, gap: 1em)`. Gap sets space between a figure and its caption.
- `render`\
  Defaults to `auto`. Pass a function that receives `supplement`, `number`, `body`, and `kind` in one dictionary.
  For example, use `render: it => strong[#it.supplement #it.number. #it.body]`.

### `link`

- `font`\
  Defaults to `auto`, which uses your code font for web links.
- `size`, `fill`, `underline`\
  Defaults to `(size: 0.85em, fill: blue.darken(20%), underline: true)`.

### `outlines`

- `toc`\
  type: [bool]\
  default: `true`\
  description: Show DAFTAR ISI.

- `depth`\
  type: [int]\
  default: `3`\
  description: Heading levels in DAFTAR ISI.

- `tables`, `figures`, `codes`\
  type: [bool]\
  default: `true`\
  description: Show DAFTAR TABEL, GAMBAR and KODE when the document has any.

- `appendices`\
  type: [bool]\
  default: `true`\
  description: Show DAFTAR LAMPIRAN when there are appendices.

- `toc-appendices`\
  type: [bool]\
  default: `false`\
  description: List each appendix in DAFTAR ISI too. `false` lists only the LAMPIRAN title, as most campus guidelines do.

- `h1`\
  type: [dictionary]\
  default: `(weight: "bold")`\
  description: Text style of chapter rows in DAFTAR ISI, like the cover styles.

- `leader`\
  type: [str], [content] or `none`\
  default: `"."`\
  description: Text repeated between an entry and its page number. `none` removes it.

- `align-titles`\
  type: [str] or `none`\
  default: `"each"`\
  description: Where titles start in Daftar Gambar, Tabel, Kode and Lampiran. `"each"` starts every title in a list at the same place, after the widest number such as "Gambar 2.10". `"shared"` uses one place for all of these lists. `none` puts each title right after its number.

- `toc-indent`\
  type: [str], [auto] or [length]\
  default: `"title"`\
  description: Where titles start in DAFTAR ISI. `"title"` aligns chapter titles and puts each lower-level row under its parent title. For example, "1.1" sits under "PENDAHULUAN". A length such as `1cm` aligns chapter titles and indents each lower level by that length. `0cm` puts those rows at the left. `auto` puts each title right after its number and uses the Typst default for the rows below.

### `footer`

- `enabled`\
  type: [bool]\
  default: `true`\
  description: Show a footer on every page except the cover.

- `left`\
  type: [content] or `none`\
  default: `none`\
  description: Footer text, above the page number.

- `show-page-number`\
  type: [bool]\
  default: `true`\
  description: Show the page number.

- `page-number-align`\
  type: [alignment]\
  default: `center`\
  description: Page number alignment.

- `text`\
  type: [dictionary]\
  default: `(size: 9pt, weight: "bold")`\
  description: Text style of `left`, like the cover styles.

- `render`\
  type: [function] or [auto]\
  default: `auto`\
  description: Draws the footer yourself. The function gets one dictionary with `number` (the page number, or `none` where it is not shown), `left` (the current footer text) and `part` (`"front"`, `"main"` or `"back"`). The other footer options, except `enabled` and `show-page-number`, no longer apply.

for example, "Halaman 3" on the right:

```typ
footer: (
  left: [Laporan Praktikum],
  render: it => grid(
    columns: (1fr, auto),
    emph(it.left), if it.number != none [Halaman #it.number],
  ),
)
```

### `code`

- `label`\
  Defaults to `auto` (Kode or Code) for code captions, lists and references. Use `none` to hide this word.

- `zebraw`\
  type: [bool] or [dictionary]\
  default: `true`\
  description: Code blocks with line numbers via [zebraw](https://typst.app/universe/package/zebraw). `false` gives a plain shaded block. A dictionary passes options to zebraw, e.g. `(lang: false)`.

- `fill`\
  type: [color]\
  default: `luma(240)`\
  description: Code block background.

- `font`\
  type: [str] or [auto]\
  default: `auto`\
  description: Code font. `auto` keeps Typst's bundled monospace font.

- `size`\
  type: [length]\
  default: `10pt`\
  description: Code text size.

### `labels`

type: [dictionary]\
default: `(:)`\
description: Replacements for body text such as outline titles and reference names.
`lang` picks defaults, and `labels` accepts your own [content] or [str].
Set cover labels in their `cover` blocks.

For example, add these replacements to your `jilid` show rule.

```typ
labels: (
  figure: "Gbr.",           // captions and refs: "Gbr. 2.1"
  toc: [ISI],               // "DAFTAR ISI"
)
```

Keys, with their `id` and `en` defaults:

- `toc`, `lof`, `lot`, `loc`, `appendix-list`: DAFTAR ISI, GAMBAR, TABEL, KODE, LAMPIRAN / TABLE OF CONTENTS, LIST OF FIGURES, TABLES, CODES, APPENDICES
- `bibliography`: DAFTAR PUSTAKA / BIBLIOGRAPHY
- `figure`, `table`, `equation`: Gambar, Tabel, Persamaan / Figure, Table, Equation
- `page`: halaman / page

For a language other than `id` or `en`, supply these words and any words that option groups require.
Jilid reports each missing option path.

## Functions

- `frontmatter(title: none, label: none)[..]`\
  description: A front matter page, such as Kata Pengantar or Abstrak. jilid puts it before the table of contents and shows the title like a chapter title, without a number. Use `==` for headings inside. With `label: <abstrak>`, `@abstrak` gives "Abstrak (halaman ii)".

- `appendix(title: none, label: none)[..]`\
  description: One appendix, such as Lampiran 1. Kuesioner. jilid puts it after the bibliography and numbers it by the order you write them. Use `==` for headings inside. With `label: <kuesioner>`, `@kuesioner` gives "Lampiran 1".

- `signature(role: none, name: none, id: none, id-label: "NIP", space: 2cm, underline-name: false, alignment: center)`\
  description: One signature block, with a role, space to sign, a name and an ID. jilid keeps the block on one page.

- `signatures(..signature, header: none, columns: 2, gutter: 1cm)`\
  description: Signature blocks in rows, under a header that spans the full width, such as the place, the date and "Mengetahui,". Names in a row are level. If the last row has fewer signatures, jilid puts it in the center.

- `set-footer-text(content)`\
  description: Changes the footer text from this page on. If you give `none`, jilid shows the `footer.left` text again.

- `zebraw`\
  description: The zebraw package, for highlighted lines and comments in code blocks.

## Migrating from 0.2

| 0.2 option | Replacement |
| --- | --- |
| `cover.top` | Set `above` on your first visible block. |
| `cover.logo-width` | `cover.logo.width` |
| `cover.kind-pos` | Move `kind` in `cover.order`. |
| `cover.gap` | Set `above` on `cover.course`, `cover.lecturers`, or `cover.students`. |
| `cover.gap-institution` | Set `above` on your first visible institution block. |
| `cover.gap-logo` | Set `above` on `cover.logo` and your next visible block. |
| `cover.student-columns` | `cover.students.columns` |
| `cover.student-id-pos` | `cover.students.id-pos` |
| `cover.details` | `cover.cover-details` |
| `cover.label` | Set each block's `size` or pass styled label content. |
| `cover.lecturer-name` | `cover.lecturers` |
| `cover.student-name` | `cover.students` |
| `cover.id` | Set `size` on `cover.lecturers` or `cover.students` to size IDs with names. |
| `cover.institution` | Style `cover.university`, `cover.faculty`, `cover.department`, `cover.program`, and `cover.year` individually. |
| `cover.institution-order` | List all visible blocks in `cover.order`, including institution lines. |
| `cover.institution-render` | Insert custom content in `cover.order` or draw your entire cover with `cover.render`. |
| `labels.course`, `labels.lecturer`, `labels.students` | `cover.course.label`, `cover.lecturers.label`, `cover.students.label` |
| `labels.lecturer-id`, `labels.student-id` | `cover.lecturers.id-label`, `cover.students.id-label` |
| `labels.faculty`, `labels.department`, `labels.program` | `cover.faculty.label`, `cover.department.label`, `cover.program.label` |
| `cover.render` callback data | Use `it.cover-details` and supply any labels or institution prefixes in your function. |
| `typography.font-family`, `typography.font-size` | `text.font`, `text.size` |
| `typography.caption-size`, `typography.caption-gap`, `typography.caption` | `caption.size`, `caption.gap`, `caption.render` |
| `typography.url` | `link` |
| `paragraph.list-indent`, `paragraph.marker-width` | `list.indent`, `list.marker-width` |
| `headings.h1`, `headings.h2`, `headings.h3`, `headings.h4` | `chapter`, `section`, `subsection`, `subsubsection` |
| `headings.appendix` | `appendix` |
| `headings.h1.pagebreak`, `headings.h1.uppercase`, `headings.appendix.uppercase` | `chapter.page-break`, `chapter.upper`, `appendix.upper` |
| `numbering.chapter`, `numbering.appendix` | `chapter.numbering`, `appendix.numbering` |
| `numbering.heading` | Set `numbering` on `section`, `subsection`, and `subsubsection`. Include parent counting symbols in each pattern that needs them. |
| `numbering.appendix-prefix` | `appendix.show-number`. Set `appendix.weight: "bold"` if you previously hid numbers and want to keep bold titles. |
| `labels.chapter`, `labels.section`, `labels.code` | `chapter.label`, `section.label`, `code.label` |
| `labels.appendix`, `labels.appendix-short`, `labels.appendices` | `appendix.label`, `appendix.short-label`, `appendix.group-title` |

## Migrating from 0.1

- `appendices[]` becomes one `appendix(title: [..])[..]` per appendix.
- `frontmatter[= Title ..]` becomes `frontmatter(title: [Title])[..]`.
- `frontmatter` no longer takes `numbering`, `start-page` or `outlined`.
- `margin` is `"digital"` by default. For the old margins, set `margin: "print"`.
- For bold italic underlined lecturer names, set `cover: (lecturers: (weight: "bold", style: "italic", underline: true))`.
- DAFTAR ISI lines up titles and starts sub-chapter rows under the chapter title. For the old look, set `outlines: (toc-indent: auto)`.

## Contributing

Open a [GitHub issue](https://github.com/shuretokki/jilid/issues) to ask a question,
report a bug, or request a campus rule. Pull requests are welcome. See the
[contributor guide](https://github.com/shuretokki/jilid/blob/v0.2.0/CONTRIBUTING.md)
for setup and checks.

## License

Jilid is licensed under **MIT**. Files in `template/` are licensed under
**MIT-0** and can be used without attribution. See [LICENSE](LICENSE).

Copyright © 2026 Tri Rianto Utomo

[alignment]: https://typst.app/docs/reference/layout/alignment/
[array]: https://typst.app/docs/reference/foundations/array/
[auto]: https://typst.app/docs/reference/foundations/auto/
[bibliography-fn]: https://typst.app/docs/reference/model/bibliography/
[bool]: https://typst.app/docs/reference/foundations/bool/
[color]: https://typst.app/docs/reference/visualize/color/
[content]: https://typst.app/docs/reference/foundations/content/
[dictionary]: https://typst.app/docs/reference/foundations/dictionary/
[function]: https://typst.app/docs/reference/foundations/function/
[int]: https://typst.app/docs/reference/foundations/int/
[length]: https://typst.app/docs/reference/layout/length/
[page margin]: https://typst.app/docs/reference/layout/page/#parameters-margin
[paper size string]: https://typst.app/docs/reference/layout/page/#parameters-paper
[str]: https://typst.app/docs/reference/foundations/str/
[text]: https://typst.app/docs/reference/text/text/
