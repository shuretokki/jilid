#import "utils.typ": one-of

#let cover-order = (
  "title",
  "kind",
  "subtitle",
  "cover-details",
  "logo",
  "course",
  "lecturers",
  "students",
  "university",
  "faculty",
  "department",
  "program",
  "year",
)
// write each block out in full. Tinymist suggests only keys of literal dictionaries.
#let cover-defaults = (
  order: cover-order,
  title: (
    size: 18pt,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  kind: (
    size: 14pt,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  subtitle: (
    size: 18pt,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  cover-details: (
    size: 14pt,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  logo: (width: 8cm, above: auto),
  course: (
    size: 1em,
    weight: "bold",
    upper: false,
    underline: false,
    above: auto,
    label: auto,
  ),
  lecturers: (
    size: 1em,
    weight: "bold",
    upper: false,
    underline: false,
    above: auto,
    label: auto,
    id-label: auto,
    id-pos: "below",
  ),
  students: (
    size: 1em,
    weight: "regular",
    upper: false,
    underline: false,
    above: auto,
    label: auto,
    id-label: auto,
    id-pos: "right",
    columns: auto,
  ),
  university: (
    size: 1em,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  faculty: (
    size: 1em,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
    label: auto,
  ),
  department: (
    size: 1em,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
    label: auto,
  ),
  program: (
    size: 1em,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
    label: auto,
  ),
  year: (
    size: 1em,
    weight: "bold",
    upper: true,
    underline: false,
    above: auto,
  ),
  render: auto,
)

#let cover-spacing-rule = (
  check: v => (
    v == auto or type(v) == length or (type(v) == fraction and v >= 0fr)
  ),
  message: "must be auto, a length or a nonnegative fraction",
)
#let cover-label-rule = (
  check: v => v in (auto, none) or type(v) in (str, content),
  message: "must be auto, none, a string or content",
)
#let cover-id-position-rule = one-of("right", "below")
#let check-cover-order(order, prefix) = {
  let choices = ". Valid block names: " + cover-order.map(repr).join(", ") + "."
  let msg = prefix + "option `cover.order` "
  assert(type(order) == array, message: msg + "must be an array" + choices)
  let seen = ()
  for item in order {
    if type(item) == content { continue }
    assert(
      item in cover-order,
      message: msg + "has unknown block " + repr(item) + choices,
    )
    assert(
      item not in seen,
      message: msg + "repeats block " + repr(item) + choices,
    )
    seen.push(item)
  }
}

#let cover-rules = (:)
#for name in cover-order {
  let path = "cover." + name
  cover-rules.insert(path + ".above", cover-spacing-rule)
  for key in ("label", "id-label") {
    if key in cover-defaults.at(name) {
      cover-rules.insert(path + "." + key, cover-label-rule)
    }
  }
}

// use named text arguments from https://typst.app/docs/reference/text/text/#parameters
#let cover-text-args = (
  "font",
  "fallback",
  "style",
  "weight",
  "stretch",
  "size",
  "fill",
  "stroke",
  "tracking",
  "spacing",
  "cjk-latin-spacing",
  "baseline",
  "overhang",
  "top-edge",
  "bottom-edge",
  "lang",
  "region",
  "script",
  "dir",
  "hyphenate",
  "costs",
  "kerning",
  "alternates",
  "stylistic-set",
  "ligatures",
  "discretionary-ligatures",
  "historical-ligatures",
  "number-type",
  "number-width",
  "slashed-zero",
  "fractions",
  "features",
  "variations",
)
#let cover-text-styles = (
  cover-order.filter(k => k != "logo").map(k => "cover." + k)
)
