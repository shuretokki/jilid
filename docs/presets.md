# University presets

A preset turns a campus writing guide into Jilid options.
This page explains how to add one and which rules every bundled preset follows.

Bahasa Indonesia: [Tambahkan kampus Anda](./presets.id.md)

## Add your university

You need your campus guide as a public link and a GitHub account. You do not need to edit `src/`.

1. **Create a preset.** [Set up your tools](../.github/CONTRIBUTING.md#tools). Run `just new-preset <campus>-<year>` using your guide's year. For a faculty guide, use `<campus>-<faculty>-<year>` as your preset name.
2. **Fill it in.** Set `meta.contributor` to your GitHub username and `options.university` to your university name. Add your guide URL and leave out layout options your guide does not mention. README lists [every option](../README.md#configuration).
3. **Lock exact rules.** Add a lock only where your guide states an exact value. Give each lock a short reason and a printed page number from your guide.
4. **Test it.** Run `just presets` to update `presets/mod.typ` and README's [bundled presets table](../README.md#bundled-presets). Run `just test-update preset-<name>` and review each image in its `ref` folder. Run `just check`.
5. **Open a pull request.** Link your guide and list every value you chose because your guide leaves it open or contradicts itself.

If you cannot write Typst, open a [campus preset request](https://github.com/shuretokki/jilid/issues/new/choose).

### Example

```typ
#let preset = (
  meta: (
    name: "example-ft-2025",
    status: "unofficial",
    guide-url: "https://example.ac.id/guide.pdf",
    guide-year: 2025,
    contributor: "your-github-name",
    min-version: "0.3.0",
  ),
  options: (
    university: "Example University",
    paper: "a4",
    text: (font: "Times New Roman", size: 12pt),
    chapter: (size: 14pt),
  ),
  locks: (
    "chapter.size": (reason: "Chapter titles are 14 pt", page: 11),
  ),
)
```

Set `min-version` to a Jilid version that has every option your preset uses.

### Line spacing

Word and Typst measure line spacing differently. These values match 12 pt Times New Roman:

| Guide says | `leading` |
| --- | --- |
| Single | `0.49em` |
| 1.15 | `0.66em` |
| 1.5 | `1.06em` |
| Double | `1.64em` |

## Policy

### Names and years

- Use your campus's official abbreviation in lowercase, then its guide's year.
- A new guide gets a new file. An old preset stays available for students who started under it.
- Name its replacement in your old preset, as in `replaced-by: "example-ft-2026"` under `meta`. Jilid then prints a brief warning, and that old preset keeps working.
- A name without a year selects its newest year, and README recommends full names for final documents.

### What a preset may contain

- Layout, printed words, and names of a university and faculty.
- No logos, seals, trademarks, student data, or text copied from a guide. Lock reasons use your own words.
- No guide files. Link to a guide on its campus site. If you can, save that page in [Wayback Machine](https://web.archive.org/) and add its copy's link to your pull request, because campus links often move.

### Status

Contributors submit `unofficial`. A maintainer sets any other status during review.

| Status | Meaning |
| --- | --- |
| `unofficial` | Nobody has compared this preset with a guide yet. |
| `guide-based` | A maintainer compared every lock with a published guide. No university has reviewed it. |
| `endorsed` | A university confirmed this preset in public, and README links to that confirmation. |

Only `endorsed` means that a university knows about a preset. Every other preset is unofficial work by volunteers, and students still check their current guide and ask their supervisor.

### Licence

- Your preset file falls under this repository's [MIT licence](../LICENSE), and you confirm that you may share it.
- A guide belongs to its campus. A preset records its rules as values only.
- A university's name appears only to say which guide a preset follows.

### Changes and releases

- Presets ship with Jilid releases. Only a maintainer publishes to Typst Universe.
- A merged preset ships in Jilid's next release. Releases have no fixed date, because Typst reviews each version before it appears on Typst Universe.
- To use a merged preset before its release, save its file next to your report and load it as a [local preset](../README.md#use-a-local-preset).
- A published Jilid version never changes. A report that pins its version keeps its layout.
- A correction to an existing preset can change page layout. Its changelog entry says what changes.

### Review checklist

A maintainer checks each item before merging:

- [ ] Its name, year and guide link match.
- [ ] Each lock matches its guide page.
- [ ] Values without a source are unlocked and listed in its pull request.
- [ ] It has no logos, personal data or copied guide text.
- [ ] Its visual test covers a cover, front matter, a chapter, a table, a figure, a bibliography and an appendix.
- [ ] README lists it with its status.
- [ ] If it follows a newer guide, its older preset has `replaced-by`.
