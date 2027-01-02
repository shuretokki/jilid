#import "../state.typ": has-divider, section, sections
#import "../pages/breaks.typ": opening-break
#import "../utils.typ": h1-title, heading-number, section-style, styled

#let title-end = <jilid-title-end>
#let body-elements = selector.or(
  par,
  figure,
  table,
  image,
  raw,
  list,
  enum,
  terms,
  math.equation,
  title-end,
)

/// Tell in context whether only space separates this place from a previous title.
///
/// Return false after a chapter title, which sets its own space.
#let follows-title() = {
  let last = query(body-elements.before(here())).at(-1, default: none)
  last != none and last.func() == metadata
}

#let heading-rules(cfg, body) = {
  let chapter = cfg.chapter
  let chapter-style = chapter
  for key in ("label", "numbering", "upper", "above", "below", "page-break") {
    let _ = chapter-style.remove(key)
  }
  let appendix-style = cfg.appendix
  for key in (
    "label",
    "short-label",
    "group-title",
    "divider-page",
    "align",
    "numbering",
    "show-number",
    "upper",
  ) {
    let _ = appendix-style.remove(key)
  }
  set heading(
    numbering: (..nums) => heading-number(cfg, section.get(), nums.pos()),
    supplement: if cfg.section.label == none { [] } else { cfg.section.label },
  )

  show heading: it => {
    set text(weight: "bold")
    set par(first-line-indent: 0pt)

    if it.level == 1 {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: raw)).update(0)
      counter(math.equation).update(0)

      context {
        let sec = section.get()
        let numbered = it.numbering != none and sec != sections.front
        let appendix = sec == sections.back and numbered
        let title = h1-title(cfg, it.body, appendix: appendix)

        let n = if numbered { heading-number(cfg, sec, counter(heading).get()) }
        let label = if not numbered {
          title
        } else if appendix {
          let title = styled(appendix-style, title)
          if cfg.appendix.show-number and n != none [#n. #title] else { title }
        } else if n == none {
          title
        } else {
          [#n \ #title]
        }

        // a first appendix shares its page with a LAMPIRAN title, unless that title has a divider page.
        let first-appendix = appendix and counter(heading).get().first() == 1
        let divider = has-divider(cfg) and sec == sections.back
        let shared = it.at("label", default: none) == <jilid-shared-list>
        if (
          divider
            or (
              chapter.page-break != false and not first-appendix and not shared
            )
        ) {
          if sec == sections.main { opening-break(cfg) } else {
            pagebreak(weak: true)
          }
        }

        if divider and not numbered {
          v(1fr)
          align(center, styled(chapter-style, label))
          v(1fr)
        } else {
          align(if appendix { cfg.appendix.align } else { center })[
            #v(chapter.above)
            #styled(chapter-style, [#label])
            #v(chapter.below)
          ]
        }
      }
    } else {
      let style = section-style(cfg, it.level)
      let above = style.remove("above")
      let below = style.remove("below")
      let after = style.remove("after-heading", default: auto)
      let x = style.remove("indent")
      let up = style.remove("upper")
      let _ = style.remove("numbering")
      let _ = style.remove("label", default: none)
      let title = if up { upper(it.body) } else { it.body }
      if after == auto { v(above, weak: true) } else {
        context v(if follows-title() { after } else { above }, weak: true)
      }
      context {
        let n = heading-number(
          cfg,
          section.get(),
          counter(heading).get(),
          pattern: it.numbering,
        )
        if type(n) == str { n = n.trim() }
        styled(style, [#h(x)#if n != none [#n ]#title#metadata(none)#title-end])
      }
      v(below, weak: true)
    }
  }

  body
}
