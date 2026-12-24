#import "config.typ": margin-presets

#let replaced-options = (
  "cover.top": "set `above` on your first visible block",
  "cover.logo-width": "use `cover.logo.width`",
  "cover.kind-pos": "move `kind` in `cover.order`",
  "cover.gap": "set `cover.course.above`, `cover.lecturers.above` or `cover.students.above`",
  "cover.gap-institution": "set `above` on your first visible institution block",
  "cover.gap-logo": "set `cover.logo.above` and `above` on your next visible block",
  "cover.student-columns": "use `cover.students.columns`",
  "cover.student-id-pos": "use `cover.students.id-pos`",
  "cover.details": "use `cover.cover-details`",
  "cover.label": "set `size` on each labeled block or style its `label` content",
  "cover.lecturer-name": "use `cover.lecturers`",
  "cover.student-name": "use `cover.students`",
  "cover.id": "set `size` on `cover.lecturers` or `cover.students` for IDs",
  "cover.institution": "style `cover.university`, `cover.faculty`, `cover.department`, `cover.program` and `cover.year` individually",
  "cover.institution-order": "use `cover.order` for all blocks, including institution lines",
  "cover.institution-render": "insert your institution content in `cover.order` or use `cover.render`",
  "labels.course": "use `cover.course.label`",
  "labels.lecturer": "use `cover.lecturers.label`",
  "labels.lecturer-id": "use `cover.lecturers.id-label`",
  "labels.students": "use `cover.students.label`",
  "labels.student-id": "use `cover.students.id-label`",
  "labels.faculty": "use `cover.faculty.label`",
  "labels.department": "use `cover.department.label`",
  "labels.program": "use `cover.program.label`",
  headings: "use `chapter`, `section`, `subsection`, `subsubsection` and `appendix` for `h1`, `h2`, `h3`, `h4` and `appendix`. Rename `uppercase` to `upper` and `pagebreak` to `page-break`",
  "typography.font-family": "use `text.font`",
  "typography.font-size": "use `text.size`",
  "typography.caption-size": "use `caption.size`",
  "typography.caption-gap": "use `caption.gap`",
  "typography.caption": "use `caption.render`",
  "typography.url": "use `link`",
  "paragraph.list-indent": "use `list.indent`",
  "paragraph.marker-width": "use `list.marker-width`",
  "numbering.chapter": "use `chapter.numbering`",
  "numbering.heading": "use `section.numbering`, `subsection.numbering` and `subsubsection.numbering`",
  "numbering.appendix": "use `appendix.numbering`",
  "numbering.appendix-prefix": "use `appendix.show-number`",
  "labels.chapter": "use `chapter.label`",
  "labels.section": "use `section.label`",
  "labels.appendix": "use `appendix.label`",
  "labels.appendix-short": "use `appendix.short-label`",
  "labels.appendices": "use `appendix.group-title`",
  "labels.code": "use `code.label`",
)

#let check-replaced-options(options, source: none) = {
  let prefix = if source == none { "jilid: " } else {
    "jilid: " + source + ": "
  }
  for (path, replacement) in replaced-options {
    let keys = path.split(".")
    let opts = if keys.len() == 1 { options } else {
      options.at(keys.first(), default: none)
    }
    assert(
      type(opts) != dictionary or keys.last() not in opts,
      message: prefix
        + "`"
        + path
        + "` was replaced. Please "
        + replacement
        + ".",
    )
  }
}

// Turn one person or a list of people into a list.
// `option` is the argument name that errors show.
#let people(value, option) = {
  let list = if type(value) == dictionary { (value,) } else { value }
  let example = option + ": ((name: \"Nama\", id: \"1001\"),)"
  assert(
    type(list) == array,
    message: "jilid: `"
      + option
      + "` must be a list of people, e.g. `"
      + example
      + "`.",
  )
  for p in list {
    assert(
      type(p) == dictionary and "name" in p,
      message: "jilid: each entry of `"
        + option
        + "` must be `(name: .., id: ..)`, e.g. `"
        + example
        + "`. Got "
        + repr(p)
        + ".",
    )
  }
  list
}

#let content-arg(value, option, example) = assert(
  value == none or type(value) == content,
  message: "jilid: `"
    + option
    + "` must be content, e.g. `"
    + example
    + "`, not a path string.",
)

// Check the arguments outside the option groups.
// `config.rules` checks the option groups.
#let check-args(
  logo: none,
  bibliography: none,
  cover-details: (),
  margin: none,
) = {
  content-arg(logo, "logo", "logo: image(\"logo.png\")")
  content-arg(
    bibliography,
    "bibliography",
    "bibliography: bibliography(\"refs.bib\")",
  )
  for row in cover-details {
    assert(
      type(row) == array and row.len() == 2,
      message: "jilid: each `cover-details` entry must be a (label, value) pair, e.g. `(([Mitra Kolaborator], [Nama Mitra]),)`. Note the trailing comma for a single entry.",
    )
  }
  assert(
    type(margin) != str or margin in margin-presets,
    message: "jilid: `margin` must be \"print\", \"digital\" or a `page.margin` value such as `2.5cm` or `(x: 2cm, y: 3cm)`.",
  )
}
