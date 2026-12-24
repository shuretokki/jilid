#import "@preview/tidy:0.4.3": parse-module
#import "/lib.typ"

#let sources = (
  ("/lib.typ",)
    + read("/lib.typ")
      .matches(regex(`(?m)^#import "([^@"\n]+\.typ)"`.text))
      .map(hit => "/" + hit.captures.first().trim("/", at: start))
)
#let api-docs = (
  sources.map(path => parse-module(read(path)).functions).flatten()
)
#let missing-descriptions = ()

#for (name, value) in dictionary(lib) {
  // use https://typst.app/universe/package/zebraw for this external re-export.
  if type(value) != function or name == "zebraw" { continue }
  let doc = api-docs.find(entry => entry.name == name)
  if doc == none or doc.description.trim() == "" {
    missing-descriptions.push(name + ": missing description")
  }
  if doc != none {
    for (arg, param) in doc.args {
      if (
        not arg.starts-with("..")
          and param.at("description", default: "").trim() == ""
      ) {
        missing-descriptions.push(name + "." + arg + ": missing description")
      }
    }
  }
}

#assert(
  missing-descriptions.len() == 0,
  message: missing-descriptions.join("\n", default: ""),
)
