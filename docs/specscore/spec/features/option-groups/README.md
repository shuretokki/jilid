---
format: https://specscore.md/feature-specification
status: In Review
---

# Feature: Option groups

> [SpecScore.**Studio**](https://specscore.studio): | [Explore](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=explore) | [Edit](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=edit) | [Ask question](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=ask) | [Request change](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/option-groups?op=request-change) |
**Status:** In Review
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
| `subsection` | As `section`, without `label`, with `numbering: "1.1.1."` and `above: 14pt` |
| `subsubsection` | As `subsection`, with `numbering: "1.1.1.1."` and `above: 12pt`. It covers every deeper level. |
| `appendix` | `label: auto`, `short-label: auto`, `group-title: auto`, `numbering: "1"`, `show-number: true`, `weight: "regular"`, `upper: false` |
| `caption` | `size: 10pt`, `gap: 1em`, `render: auto` |
| `link` | `font: auto`, `size: 0.85em`, `fill: blue.darken(20%)`, `underline: true` |
| `code` | `label: auto`, `font: auto`, `size: 10pt`, `fill: luma(240)`, `zebraw: true` |
| `figure`, `equation` | `label: auto` |
| `table` | `label: auto`, `size: 10pt`, `breakable: false`, `header: (fill: none, weight: "regular")` |
| `page-numbers` | `front`, `body`, `chapter-start`, and `appendix` positions, `front-numbering: "i"`, `appendix-count: "body"`, `label: auto` |
| `footer` | `left`, `center`, `right`, `size: 9pt`, `weight: "bold"`, `render: auto` |
| `outlines` | `order`, one dictionary per list, `leader: "."`, `align-titles: "each"` |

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

### Page numbers

Positions SHALL use Typst alignments, such as `top + right` or `bottom + center`. `none` prints no number.
Every position defaults to `bottom + center`. `appendix: auto` follows `body`.
`chapter-start` sets pages that open a chapter or an appendix group.
`appendix-count` is `"body"` or `"front"` and names which count appendix pages continue.

### Tables

`table.breakable` SHALL let a table figure continue on its next page.
`table.header` SHALL style cells in a `table.header` element, or a first row when a table has none.

### Outlines

`outlines.order` SHALL list `contents`, `tables`, `figures`, `code`, and `appendices`, in that default order.
It follows `cover.order`: a given list replaces it, and leaving a name out hides that list.
Each list accepts `title: auto`. `contents` also accepts `depth: 3`, `indent: "title"`, `appendices: false`, and `chapter: (weight: "bold")`.
A list without entries SHALL print nothing.

### Other arguments

`cover: none` SHALL replace `include-cover: false`. A new `bibliography-title` argument defaults to `auto`.
`labels` SHALL be removed after every word has its place.

### Editor suggestions

`jilid` SHALL declare each group's defaults in its signature as dictionaries written out in full.
Tinymist SHALL suggest settings inside every group.
A group left at its default SHALL NOT override or trip a preset.

### Errors

Each replaced name SHALL stop with an error that states its replacement.
An unknown setting SHALL stop with an error that lists valid settings for that group.

### Presets

Presets SHALL set and lock any group by path, such as `chapter.size` or `page-numbers.body`.

### Delivery

This feature lands in two changes before 0.3.0.
First: `text`, `paragraph`, `list`, `chapter`, `section`, `subsection`, `subsubsection`, `appendix`, `caption`, `link`, and `code`.
Second: `figure`, `equation`, `table`, `page-numbers`, `footer`, `outlines`, `cover: none`, `bibliography-title`, and removal of `labels`.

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
*This document follows the https://specscore.md/feature-specification*
