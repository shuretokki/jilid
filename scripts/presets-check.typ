#import "/presets/mod.typ": registry
#import "/src/preset.typ": resolve-options

#let nonempty-string(value) = type(value) == str and value.trim() != ""

#let check-metadata() = {
  let errors = ()
  for (name, entry) in registry {
    let meta = entry.meta
    let opts = entry.options
    let status = meta.at("status", default: none)
    let url = meta.at("guide-url", default: none)
    let year = int(name.split("-").last())
    if meta.at("name", default: none) != name {
      errors.push(name + ": meta.name must match its registry name")
    }
    if meta.at("guide-year", default: none) != year {
      errors.push(name + ": meta.guide-year must match its registry year")
    }
    if status not in ("unofficial", "guide-based", "endorsed") {
      errors.push(
        name + ": meta.status must be unofficial, guide-based, or endorsed",
      )
    }
    if not nonempty-string(meta.at("contributor", default: none)) {
      errors.push(name + ": meta.contributor must be a nonempty string")
    }
    if not nonempty-string(opts.at("university", default: none)) {
      errors.push(name + ": options.university must be a nonempty string")
    }
    let newer = meta.at("replaced-by", default: none)
    if newer != none and (newer == name or newer not in registry) {
      errors.push(name + ": meta.replaced-by must name another bundled preset")
    }
    let https = type(url) == str and url.starts-with("https://")
    if not https and not (status == "unofficial" and url == none) {
      errors.push(name + ": meta.guide-url must be HTTPS or none if unofficial")
    }
  }
  assert(errors.len() == 0, message: errors.join("\n", default: ""))
}

#let check-options() = {
  for name in registry.keys() {
    let _ = resolve-options(name, registry, (:))
  }
}

#let readme-table() = {
  let rows = ("| Name | For | Guide | Status |", "| --- | --- | --- | --- |")
  for (name, entry) in registry {
    let opts = entry.options
    let place = opts.at("university", default: "")
    if "faculty" in opts { place += ", " + opts.faculty }
    let url = entry.meta.guide-url
    let year = name.split("-").last()
    let guide = if url != none {
      "[" + year + ", in Indonesian](" + url + ")"
    } else { year }
    let label = "`" + entry.meta.status + "`"
    let newer = entry.meta.at("replaced-by", default: none)
    if newer != none { label += ", replaced by `" + newer + "`" }
    let cells = ("`" + name + "`", place, guide, label)
    rows.push("| " + cells.join(" | ") + " |")
  }
  rows.join("\n")
}
