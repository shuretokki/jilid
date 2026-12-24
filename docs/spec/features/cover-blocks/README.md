---
format: https://specscore.md/feature-specification
status: Stable
---

# Feature: Cover blocks

> [SpecScore.**Studio**](https://specscore.studio): | [Explore](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/cover-blocks?op=explore) | [Edit](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/cover-blocks?op=edit) | [Ask question](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/cover-blocks?op=ask) | [Request change](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/cover-blocks?op=request-change) |
**Status:** Stable
**Source Ideas:** —

## Summary

Edit a cover with settings that match what it prints.

## Problem

Cover options use names that do not match what a cover prints.
Changing one list of students takes `student-name`, `id`, `student-columns`, `student-id-pos`, `label`, and `labels.students`.
Editors suggest no cover options, because `jilid` declares `cover: (:)` and documents it as a plain dictionary.
Users work around fixed spacing and shared styles with empty values and manual bold text.

## Behavior

### Blocks

Each cover block SHALL have its `jilid` argument's name: `title`, `kind`, `subtitle`, `cover-details`, `logo`, `course`, `lecturers`, `students`, `university`, `faculty`, `department`, `program`, and `year`.
`cover` SHALL accept one dictionary per block, plus `order` and `render`.

```typ
cover: (
  title: (size: 14pt),
  logo: (width: 7cm),
  students: (label: [Oleh], columns: 1),
)
```

### Order

`order` SHALL list blocks from top to bottom.
Its default is `title`, `kind`, `subtitle`, `cover-details`, `logo`, `course`, `lecturers`, `students`, `university`, `faculty`, `department`, `program`, `year`.
A given `order` replaces this list. Leaving a name out hides its block.
Content in `order` prints at that place. Strings always name a block.
A block without a value SHALL print nothing and take no space.
An unknown or repeated name SHALL stop with an error that lists valid names.

### Shared settings

Every text block SHALL accept `size`, `weight`, `upper`, `underline`, `above`, and any other Typst `text` argument.
`logo` SHALL accept `width` and `above`.
Style settings apply to a block's value. Its label and IDs follow only `size`. A user can pass styled content as a label.
Institution labels such as `FAKULTAS` are part of their line and take its full style.
An institution line that is too wide SHALL break after its label. Its value starts on a new line.
A detail pair with one empty side prints its other side.

### Space

`above` SHALL accept a length, a fraction, or `auto`, which is its default.
Blocks form four groups: titles (`title` to `cover-details`), `logo`, people (`course` to `students`), and institution (`university` to `year`).
With `auto`, a first visible block starts 2 cm below its top margin, and a block that starts a new group takes one share of leftover height.
Other blocks keep a small gap that suits their group.
Own content belongs to its previous block's group.
A share SHALL keep at least 0.5 cm.

### Labels

`course`, `lecturers`, `students`, `faculty`, `department`, and `program` SHALL accept `label`.
`lecturers` and `students` SHALL accept `id-label` and `id-pos`, which is `"right"` or `"below"`. `id-label` defaults to `none`. `students` SHALL accept `columns`.
`auto` uses built-in words for `lang`, `none` prints no label, and any other value replaces it.
A document in another language SHALL stop with an error that names each visible label it must set.
`labels` SHALL no longer accept cover words.

### Defaults

Titles, kinds, subtitles, detail values, and institution lines print in bold capitals.
Course names and lecturer names print in bold.
Student names, labels, and IDs print in regular weight.

### Editor suggestions

`jilid` SHALL declare cover defaults in its signature, and its documentation comments SHALL NOT hide those keys.
Tinymist SHALL suggest block names inside `cover: (...)` and settings inside each block.
A preset value SHALL still apply when a user leaves `cover` unset.

### Errors

An unknown setting SHALL stop with an error that lists valid settings for that block.
Each name from 0.2.0 that this feature replaces SHALL stop with an error that states its replacement.
A cover taller than its page SHALL stop with an error that states its excess height and which settings reduce it.

### Presets

Presets SHALL set and lock cover settings by path, such as `cover.title.size` or `cover.order`.

### Outside this feature

- Constructor functions for blocks, visibility switches, and automatic font shrinking.
- Other option groups, which follow these rules in later changes before 0.3.0.

## Acceptance Criteria

### Small edit

- **WHEN** a user sets only `cover.title.size`.
- **THEN** every other cover setting keeps its default.

### Reordered blocks

- **WHEN** a user places `kind` before `title` and removes `year`.
- **THEN** a cover starts with its kind, 2 cm below its margin, and prints no year.

### Own content

- **WHEN** `order` holds `[Own text]` between two names.
- **THEN** that text prints between those blocks.

### Missing values

- **WHEN** a document sets no logo, or passes a detail pair with an empty value.
- **THEN** no blank line or gap remains.

### Wrong names

- **WHEN** a user writes an unknown block, a repeated block, or an unknown setting.
- **THEN** compilation stops with an error that names its path and lists valid choices.

### Upgrade from 0.2.0

- **WHEN** a document uses `kind-pos`, `institution-order`, or another replaced name.
- **THEN** compilation stops with an error that names its replacement.

### Editor

- **WHEN** a user asks for suggestions inside `cover: (...)` or `cover: (students: (...))`.
- **THEN** Tinymist lists its block names or settings.

### Tall cover

- **WHEN** a cover does not fit on one page with one to three student columns.
- **THEN** compilation stops with an error that states its excess height.

### Preset

- **WHEN** a preset sets and locks `cover.title.size`, and a user leaves `cover` unset or changes another block.
- **THEN** that preset's title size applies without an error.

## Open Questions

None at this time.

---

This document follows <https://specscore.md/feature-specification>.
