#import "../state.typ": page-label, section
#import "../utils.typ": heading-number

#let ref-rules(cfg, body) = {
  show ref: it => {
    let el = it.element
    if el == none or el.func() != heading or it.form == "page" { return it }
    let loc = el.location()

    context {
      let supplement = it.supplement
      if type(supplement) == function { supplement = supplement(el) }
      let nums = counter(heading).at(loc)
      let n = heading-number(
        cfg,
        section.at(loc),
        nums,
        pattern: el.numbering,
        supplement: supplement,
      )
      if n == none {
        let name = if supplement not in (none, auto) { supplement } else {
          el.body
        }
        let word = cfg.page-numbers.label
        link(
          loc,
        )[#name (#if word not in (none, "", []) [#word ]#page-label(cfg, loc))]
      } else if el.level == 1 {
        link(loc, n)
      } else {
        if type(n) == str { n = n.trim(".", at: end, repeat: false) }
        let word = if supplement == auto { el.supplement } else { supplement }
        link(loc, if word in (none, "", []) { [#n] } else {
          [#word#"\u{a0}"#n]
        })
      }
    }
  }

  body
}
