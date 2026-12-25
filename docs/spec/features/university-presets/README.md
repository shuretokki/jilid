---
format: https://specscore.md/feature-specification
status: Stable
---

# Feature: University presets

> [SpecScore.**Studio**](https://specscore.studio): | [Explore](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/university-presets?op=explore) | [Edit](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/university-presets?op=edit) | [Ask question](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/university-presets?op=ask) | [Request change](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/university-presets?op=request-change) |
**Status:** Stable
**Source Ideas:** [Issue 3](https://github.com/shuretokki/jilid/issues/3)

## Summary

Load campus layout rules from versioned preset files.

## Problem

Students translate a campus guide into Jilid options by hand.
Each student repeats that work, and a wrong value can go unnoticed until review.
Contributors have no place to share campus rules without editing `src/`.

## Behavior

### Selecting a preset

`jilid` SHALL accept a `preset` option.
Its value is `none`, a preset name, or a preset dictionary.
`none` is its default and SHALL keep output identical to a document written before presets existed.
`university` keeps its current meaning as cover text.

```typ
#show: jilid.with(preset: "example-2025", title: [Judul])
```

### Names

A name SHALL follow `<campus>[-<unit>]-<year>` in lowercase, where `<year>` is a guide's four-digit year.
A unit names a faculty or program that publishes its own guide, as in `example-ft-2025`.
A name without a year SHALL load its newest year in that installed Jilid version.
An upgrade can therefore change output for a name without a year. Documentation SHALL recommend a full name for final documents.
An unknown name SHALL stop with an error that lists available presets.

### Preset files

Each bundled preset SHALL live in `presets/<name>.typ` and export one `preset` dictionary with these keys:

| Key | Holds |
| --- | --- |
| `meta` | `name`, `status`, `guide-url`, `guide-year`, `contributor`, and `min-version` |
| `options` | Values shaped like `jilid` arguments |
| `locks` | Option paths that a campus fixes, each with a reason and guide page |

`options` MAY set `lang`, `paper`, `margin`, `university`, `faculty`, and any option group, including `references`.
It SHALL NOT set titles, people, course details, `year`, `logo`, or `bibliography`.
Any other key SHALL stop with an error that names its preset.

`presets/mod.typ` SHALL list every bundled preset, because Typst import paths must be literal.
A recipe generates that file, and `just check` SHALL fail when it is out of date.
That recipe also generates README's table of bundled presets from `meta` and `options`.
`just check` SHALL fail when a bundled preset has a wrong name or year, an unknown status, no contributor, no university, an invalid lock, or no visual test. A status other than `unofficial` SHALL require a guide link.
`just new-preset <name>` SHALL create a preset file and its visual test.
Published packages SHALL include `presets/`.

### Precedence

Jilid SHALL apply its defaults, then preset options, then arguments that a user passes.
Option groups merge per key. Existing validation SHALL run on preset and user values.

`lang`, `paper`, `margin`, `university`, and `faculty` SHALL default to one private marker that means "not set".
Jilid SHALL NOT use `auto` for this purpose, because `margin: auto` already selects Typst's automatic margin.
An argument equal to a Jilid default still counts as set by a user.

### Locked options

Each key in `locks` SHALL be a dotted option path that its preset sets in `options`.
Each value SHALL hold a `reason` string and a guide `page` number.
A lock on a path that its preset does not set SHALL stop with an error.

```typ
options: (paper: "iso-b5", chapter: (size: 14pt)),
locks: (
  "paper": (reason: "B5 paper is required", page: 27),
  "chapter.size": (reason: "Chapter titles use 14 pt", page: 11),
),
```

A user value that differs from a locked value SHALL stop with an error.
That error names its option, reason, guide page, and override.
A user can override listed locks through `override`, as in `override: ("paper",)`.
An `override` path outside its preset's locks SHALL stop with an error.

### Local presets

A user can pass an imported dictionary shaped like a bundled preset.
Local presets use identical validation, precedence, and locks.
Jilid SHALL treat a local preset as `unofficial`, whatever status it declares.

### Replaced presets

A preset MAY name its replacement in `meta.replaced-by`.
Jilid SHALL then print a brief warning that names both presets, and SHALL keep its output unchanged.
`preset-list`, `preset-info` and README's table SHALL show that replacement.
`just check` SHALL fail when a bundled preset names a replacement that is not bundled.
Typst has no function for warnings. Jilid asks for a font named after its message, which Typst reports as an unknown font.

### Preset information

`preset-list()` SHALL print each bundled preset's name, university, guide and status.
`preset-info(preset)` SHALL accept a bundled name or a local dictionary, and SHALL print:

- its guide and status, with what that status means
- cover details that a user fills in, taken from its cover order
- each locked option with its value, reason and guide page
- each other option it sets, with its value

An unknown or invalid preset SHALL stop with an error that `preset` would give.

### Compatibility

A preset with a `min-version` newer than its installed Jilid version SHALL stop with an error that states both versions.

### First presets

Two guides SHALL validate this format before it is marked stable: Universitas Mulawarman FKIP 2025 and IAIN Curup 2023.
Both are bundled, as `unmul-fkip-2025` and `iain-curup-2023`.

### Outside this feature

- Layering a faculty preset on top of a campus preset. A faculty ships a complete preset instead.
- New layout options for campus guides, tracked in issue 4.
- Contributor tooling, tracked in issue 7, and review policy, tracked in issue 2.

## Acceptance Criteria

### No preset

- **WHEN** a document does not set `preset`.
- **THEN** every existing visual test passes with unchanged reference images.

### Precedence

- **WHEN** a preset sets `chapter.size` and a user sets only `chapter.below`.
- **THEN** both values apply, and other chapter options keep Jilid defaults.

### Explicit default

- **WHEN** a preset sets `margin` and a user passes `margin: "digital"`.
- **THEN** `"digital"` applies.

### Automatic margin

- **WHEN** a user passes `margin: auto`, with or without a preset.
- **THEN** Typst's automatic margin applies.

### Name without a year

- **WHEN** two years of one preset exist and a user omits its year.
- **THEN** Jilid loads its newest year.

### Unknown name

- **WHEN** a user passes a name that does not exist.
- **THEN** compilation stops with an error that lists available presets.

### Locked option

- **WHEN** a user changes a locked option.
- **THEN** compilation stops with an error that names its option, reason, and guide page.
- **AND** adding that option to `override` applies their value.

### Invalid preset

- **WHEN** a preset has an unknown key, a forbidden key, or no `status` in a bundled file.
- **THEN** compilation stops with an error that names its preset and key.

### Local preset

- **WHEN** a user passes a dictionary that matches a bundled preset.
- **THEN** both documents have identical layout.

### Preset information

- **WHEN** a user prints `preset-info` for a preset with locks.
- **THEN** each option it sets appears once, as locked or as free to change.

### Replaced preset

- **WHEN** a document uses a preset with `meta.replaced-by`.
- **THEN** compilation succeeds and prints a warning that names its replacement.

### Newer preset

- **WHEN** a preset needs a newer Jilid version.
- **THEN** compilation stops with an error that states both versions.

### Packaged template

- **WHEN** a project uses Jilid from its built package.
- **THEN** a bundled preset loads by name.

## Open Questions

None at this time.

---

This document follows <https://specscore.md/feature-specification>.
