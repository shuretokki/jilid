---
format: https://specscore.md/feature-specification
status: Stable
---

# Feature: Option groups

> [SpecScore.**Studio**](https://specscore.studio): | [Explore](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=explore) | [Edit](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=edit) | [Ask question](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=ask) | [Request change](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=request-change) |
**Status:** Stable
**Source Ideas:** —

## Summary

Group settings by what a reader sees on a page.

## Problem

Options are grouped by kind of setting, such as `numbering` or `typography`.
Changing how one chapter title looks takes `headings`, `numbering`, `labels`, and `outlines`.
Editors suggest none of these settings, because `jilid` declares each group as an empty dictionary.

## Behavior

### Groups

Each group SHALL hold every setting for one thing on a page, including its printed words.
Default output SHALL stay identical to output before this feature, page by page.

| Group | Settings and defaults |
| --- | --- |
| `text` | `font: auto`, `size: 12pt` |
| `paragraph` | `justify: true`, `indent: 0.63cm`, `leading: 0.575em`, `spacing: 1.15em` |
| `list` | `indent: 0cm`, `marker-width: 0.75cm` |
| `chapter` | `label: auto`, `numbering: "I"`, `size: 12pt`, `weight: "bold"`, `upper: true`, `above: 24pt`, `below: 18pt`, `page-break: true` |
| `section` | `label: auto`, `numbering: "1.1."`, `size: 12pt`, `weight: "bold"`, `upper: false`, `above: 24pt`, `below: 18pt`, `indent: 0cm` |
| `subsection` | As `section`, without `label`, with `numbering: "1.1.1."`, `above: 14pt` and `after-heading: auto` |
| `subsubsection` | As `subsection`, with `numbering: "1.1.1.1."` and `above: 12pt`. It covers every deeper level. |
| `appendix` | `label: auto`, `short-label: auto`, `group-title: auto`, `divider-page: false`, `align: left`, `numbering: "1"`, `show-number: true`, `weight: "regular"`, `upper: false` |
| `caption` | `size: 10pt`, `gap: 1em`, `render: auto` |
| `footnote` | `size: auto` |
| `link` | `font: auto`, `size: 0.85em`, `fill: blue.darken(20%)`, `underline: true` |
| `code` | `label: auto`, `font: auto`, `size: 10pt`, `fill: luma(240)`, `zebraw: true` |
| `figure` | `label: auto`, `above: auto`, `below: auto` |
| `equation` | `label: auto` |
| `table` | `label: auto`, `size: 10pt`, `breakable: false`, `header: (fill: none, weight: "regular")`, `lines: "all"`, `above: auto`, `below: auto` |
| `page-numbers` | `front`, `body`, `chapter-start`, and `appendix` positions, `front-numbering: "i"`, `appendix-count: "body"`, `label: auto`, `edge: auto` |
| `footer` | `left`, `center`, `right`, `line: false`, `size: 9pt`, `weight: "bold"`, `render: auto` |
| `outlines` | `order`, one dictionary per list, `leader: "."`, `align-titles: "each"` |
| `references` | `title: auto`, `leading: auto`, `spacing: auto` |

### Shared words

`size`, `weight`, `upper`, `above`, `below`, `label`, and `numbering` SHALL mean one thing in every group.
Groups that style text SHALL accept any other Typst `text` argument.
A `label` or `title` of `auto` uses built-in words for `lang`. `none` prints no word, and any other value replaces it.
A document in another language SHALL stop with an error that names each option path it must set.

### Section numbering

A numbering pattern with one counting symbol SHALL number only its own level, as in `"A."`.
A pattern with more symbols SHALL include parent levels, as in `"1.1."`.
A function gets all level numbers. `none` prints no number.
Headings, `outlines`, and references SHALL show identical numbers. References leave out a closing full stop.

### Titles in a row

`after-heading` SHALL set space above a title that directly follows another title, with no content between them.
`auto` uses `above`. Titles that follow other content SHALL always use `above`.

### Page numbers

Positions SHALL use Typst alignments, such as `top + right` or `bottom + center`. `none` prints no number.
Every position defaults to `bottom + center`. `appendix: auto` follows `body`.
`chapter-start` sets pages that open a chapter, a bibliography or an appendix.
If `appendix` has its own value, that value SHALL apply to every appendix page except its group's first page.
`appendix-count` is `"body"` or `"front"` and names which count appendix pages continue.
`edge` SHALL measure from a page's top edge to a top number's upper edge or from a page's bottom edge to a bottom number's lower edge.
`auto` keeps standard placement. A bottom number SHALL share a row with footer text when its place there is free, at footer text size. Otherwise it goes below that row. `footer.line` draws a thin line above both. A custom footer renderer controls its own layout.

### Double-sided printing

`chapter.page-break` accepts `true`, `false`, and `"odd"`.
`"odd"` SHALL open each chapter, a bibliography, and an appendix group on an odd sheet side, counted from a document's first page.
A blank page added for this purpose SHALL print no page number and no footer. It still counts as a page.
Front matter pages and single appendices SHALL start on their next page, whichever side it is.

### Appendix divider

`appendix.divider-page: true` SHALL print an appendix group title alone, in a page's center. A first appendix then starts on its next page.
This divider page SHALL print no page number, and it still counts as a page.
Without a group title, this setting SHALL change nothing.

### Footnotes

`footnote.size` SHALL set footnote text size. `auto` keeps Typst's size, relative to body text.

### Tables

`table.breakable` SHALL let a table figure continue on its next page.
`table.header` SHALL style cells in a `table.header` element, or a first row when a table has none.
`table.lines` SHALL select all cell borders, horizontal cell borders, lines around a header row and at a table's end, or no default cell borders through `"all"`, `"horizontal"`, `"header"`, and `"none"`.
Without `table.header`, a first row counts as a header row.
A Typst `table` stroke SHALL take precedence. Cover and signature tables SHALL keep their own borders.
`table.above` and `table.below` SHALL set space around table figures. `figure.above` and `figure.below` SHALL set space around image figures.

### Outlines

`outlines.order` SHALL list `contents`, `tables`, `figures`, `code`, and `appendices`, in that default order.
It follows `cover.order`: a given list replaces it, and leaving a name out hides that list.
Each list accepts `title: auto`. `contents` also accepts `depth: 3`, `indent: "title"`, `appendices: false`, and `chapter: (weight: "bold")`.
Each list SHALL accept `leading` for space between lines in a row and `spacing` for space between rows.
Both settings SHALL apply to chapter rows and lower levels in `contents`.
A list without entries SHALL print nothing.
`tables`, `figures`, `code`, and `appendices` accept `min-items: 1`. A list with fewer entries SHALL print nothing.

### References

`references.title` SHALL control a bibliography's title. A bibliography in a language without built-in labels requires a title value.
`references.leading` SHALL set space between lines within an entry. `references.spacing` SHALL set space between entries.

### Other arguments

`cover: none` SHALL replace `include-cover: false`.
`labels` SHALL be removed after every word has its place.

### Editor suggestions

`jilid` SHALL declare each group's defaults in its signature as dictionaries written out in full.
Tinymist SHALL suggest settings inside every group.
A group left at its default SHALL NOT override or trip a preset.

### Errors

Replaced names SHALL stop with one error that lists each of them with its replacement.
An unknown setting SHALL stop with an error that lists valid settings for that group.

### Presets

Presets SHALL set and lock any group by path, such as `chapter.size` or `page-numbers.body`.

### Delivery

This feature lands in two changes before 0.3.0.
First: `text`, `paragraph`, `list`, `chapter`, `section`, `subsection`, `subsubsection`, `appendix`, `caption`, `link`, and `code`.
Second: `figure`, `equation`, `table`, `page-numbers`, `footer`, `outlines`, `references`, `cover: none`, and removal of `labels`.

## Acceptance Criteria

### Unchanged output

- **WHEN** a document sets no group.
- **THEN** its pages match reference images from before this feature.

### One place per thing

- **WHEN** a user sets `chapter: (label: "BAGIAN", numbering: "1", size: 14pt)`.
- **THEN** its title, contents row, and references use that word and number, and its title prints at 14 pt.

### Letter sections

- **WHEN** a user sets `section: (numbering: "A.")` and `subsection: (numbering: "1.")`.
- **THEN** chapter two's first section is `A.`, its first subsection is `1.`, and contents rows match.

### Split page number positions

- **WHEN** a user sets `page-numbers: (body: bottom + right)`.
- **THEN** chapter openings keep a centered number and other body pages show theirs at bottom right.

### Long table

- **WHEN** a user sets `table: (breakable: true)` and a table exceeds one page.
- **THEN** it continues on its next page.

### Chapters on right-hand pages

- **WHEN** a user sets `chapter: (page-break: "odd")` and chapter one ends on an odd page.
- **THEN** a blank page without number or footer follows, and chapter two opens on an odd page.

### Short table list

- **WHEN** a user sets `outlines: (tables: (min-items: 6))` and a document has five tables.
- **THEN** no table list prints. A sixth table brings it back.

### Appendix divider page

- **WHEN** a user sets `appendix: (divider-page: true)`.
- **THEN** a group title stands alone on a page without a number, and page counting continues on a first appendix.

### Third language

- **WHEN** a user sets `lang: "de"` and leaves a needed word out.
- **THEN** compilation stops with an error that names that word's option path.

### Upgrade from 0.2.0

- **WHEN** a document uses a replaced group, setting, or `labels` key.
- **THEN** compilation stops with an error that names its replacement.

### Editor

- **WHEN** a user asks for suggestions inside any group.
- **THEN** Tinymist lists that group's settings.

## Open Questions

None at this time.

---

This document follows <https://specscore.md/feature-specification>.
