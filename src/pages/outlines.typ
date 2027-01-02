#import "../state.typ": page-label, section, sections
#import "../utils.typ": h1-title, heading-number, styled
#import "../rules/figures.typ": figure-number

// `matter.flow` puts this label after an appendix group title.
#let appendices-start = <jilid-appendices-start>
#let contents-title = <jilid-contents-title>

/// Draw one linked row of a list.
///
/// - cfg: Document options.
/// - loc: Location that this row links to.
/// - prefix: Number before a title, or `none`.
/// - title: Text of this row.
/// - width: Width of its number column. Use `none` to join number and title.
/// - sep: Content between number and title when `width` is `none`.
///
/// Return a row with a leader and a page number.
#let dotted-row(cfg, loc, prefix, title, width: none, sep: [ ]) = {
  let leader = if cfg.outlines.leader == none { h(1fr) } else {
    box(width: 1fr, inset: (x: 2pt), repeat(cfg.outlines.leader))
  }
  let page = context page-label(cfg, loc)
  link(loc, if prefix == none or width == none {
    grid(
      columns: (1fr, auto),
      column-gutter: 0.5em,
      align: (left, bottom),
      [#if prefix != none [#prefix#sep]#title #leader], page,
    )
  } else {
    grid(
      columns: (width, 1fr, auto),
      column-gutter: 0.5em,
      align: (left, left, bottom),
      prefix, [#title #leader], page,
    )
  })
}

#let heading-prefix(cfg, h) = {
  let loc = h.location()
  let sec = section.at(loc)
  let n = heading-number(
    cfg,
    sec,
    counter(heading).at(loc),
    pattern: h.numbering,
  )
  if n == none { return none }
  if h.level == 1 and sec == sections.back {
    if cfg.appendix.show-number [#n.]
  } else { [#n] }
}

#let figure-prefix(f) = {
  if f.numbering == none { return none }
  let loc = f.location()
  let n = counter(figure.where(kind: f.kind)).at(loc).first()
  if f.supplement == [] { figure-number(loc, n) } else {
    [#f.supplement #figure-number(loc, n)]
  }
}

#let widest(items) = calc.max(
  0pt,
  ..items.filter(x => x != none).map(x => measure(x).width),
)

/// Measure a number column of one list in context.
///
/// - cfg: Document options.
/// - name: `"toc"`, `"back"` or a figure kind.
///
/// Return a length, or `none` if numbers sit right before their titles.
#let number-width(cfg, name) = {
  let mode = if name != "toc" { cfg.outlines.align-titles } else if (
    cfg.outlines.contents.indent != auto
  ) { "each" }
  if mode == none { return none }
  let numbered = query(heading.where(level: 1)).filter(h => (
    h.numbering != none and h.outlined
  ))
  let in-back(h) = section.at(h.location()) == sections.back
  let rows(name) = if name == "toc" {
    numbered
      .filter(h => cfg.outlines.contents.appendices or not in-back(h))
      .map(h => styled(cfg.outlines.contents.chapter, heading-prefix(cfg, h)))
  } else if name == "back" {
    numbered.filter(in-back).map(h => heading-prefix(cfg, h))
  } else {
    query(figure.where(kind: name))
      .filter(f => f.caption != none and f.at("outlined", default: true))
      .map(figure-prefix)
  }
  let names = if mode == "shared" { ("back", image, table, raw) } else {
    (name,)
  }
  widest(names.map(rows).flatten())
}

#let outline-entry-rules(cfg, body) = {
  show outline.entry: it => {
    if (
      it.element != none
        and it.element.func() == figure
        and it.element.caption != none
    ) {
      context dotted-row(
        cfg,
        it.element.location(),
        figure-prefix(it.element),
        it.element.caption.body,
        width: number-width(cfg, it.element.kind),
        sep: [ #h(0.5em) ],
      )
    } else if it.element != none and it.element.func() == heading {
      let loc = it.element.location()
      context link(loc, it.indented(
        heading-prefix(cfg, it.element),
        it.inner(),
      ))
    } else {
      it
    }
  }

  body
}

#let outline-spacing(opts, body) = {
  show outline.entry: set par(leading: opts.leading) if opts.leading != auto
  show outline.entry: set block(spacing: opts.spacing) if opts.spacing != auto
  body
}

#let table-of-contents(cfg) = {
  let opts = cfg.outlines.contents
  let target() = {
    let has-appendices = query(appendices-start).len() > 0
    if has-appendices and not opts.appendices {
      selector(heading).before(appendices-start)
    } else { heading }
  }
  // widths: one length for each heading level, starting at level 1
  let level-widths() = {
    let hs = query(target()).filter(h => (
      h.outlined and h.numbering != none and h.level <= opts.depth
    ))
    range(1, opts.depth + 1).map(level => widest(
      hs
        .filter(h => h.level == level)
        .map(h => if level == 1 {
          styled(opts.chapter, heading-prefix(cfg, h))
        } else {
          heading-prefix(cfg, h)
        }),
    ))
  }

  set outline.entry(fill: if cfg.outlines.leader != none {
    repeat(gap: 0.15em, cfg.outlines.leader)
  })
  show outline.entry.where(level: 1): it => {
    let loc = it.element.location()
    if opts.spacing == auto { v(0.5em, weak: true) }
    context {
      let appendix = (
        it.element.numbering != none and section.at(loc) == sections.back
      )
      let title = h1-title(cfg, it.element.body, appendix: appendix)
      styled(opts.chapter, dotted-row(
        cfg,
        loc,
        heading-prefix(cfg, it.element),
        title,
        width: number-width(cfg, "toc"),
      ))
    }
  }
  show outline.entry: it => {
    let indent = opts.indent
    if it.level < 2 or indent == auto { return it }
    if opts.spacing == auto { v(0.5em, weak: true) }
    context {
      let widths = level-widths()
      let x = if indent == "title" {
        widths
          .slice(0, it.level - 1)
          .map(w => if w > 0pt { w + 0.5em } else { 0pt })
          .sum()
      } else { (it.level - 1) * indent }
      pad(left: x, dotted-row(
        cfg,
        it.element.location(),
        heading-prefix(cfg, it.element),
        it.element.body,
        width: widths.at(it.level - 1),
      ))
    }
  }

  context {
    let sel = target()
    if query(sel).any(h => (
      h.outlined
        and h.level <= opts.depth
        and h.at("label", default: none) != contents-title
    )) {
      if opts.title != none {
        [#heading(level: 1, numbering: none, opts.title)#contents-title]
      } else { pagebreak(weak: true) }
      outline-spacing(
        opts,
        outline(title: none, depth: opts.depth, target: sel),
      )
    }
  }
}

#let list-title(opts, shared) = {
  if not shared { pagebreak(weak: true) }
  if opts.title != none {
    let title = heading(level: 1, numbering: none, opts.title)
    if shared [#title <jilid-shared-list>] else { title }
  }
}

#let figure-list(kind, opts, shared) = context {
  let target = figure.where(kind: kind)
  let items = query(target).filter(f => (
    f.outlined and (f.caption != none or f.numbering != none)
  ))
  if items.len() >= opts.min-items {
    list-title(opts, shared)
    outline-spacing(opts, outline(title: none, target: target))
  }
}

#let appendix-list(cfg) = context {
  if query(appendices-start).len() == 0 {
    return
  }
  let target = heading.where(level: 1).after(appendices-start)
  let opts = cfg.outlines.appendices
  if query(target).filter(h => h.outlined).len() < opts.min-items { return }

  list-title(opts, cfg.outlines.shared-page)
  show outline.entry: it => context dotted-row(
    cfg,
    it.element.location(),
    heading-prefix(cfg, it.element),
    h1-title(cfg, it.element.body, appendix: it.element.numbering != none),
    width: number-width(cfg, "back"),
  )
  outline-spacing(opts, outline(title: none, target: target))
}

#let outlines(cfg) = {
  set par(leading: 0.65em)
  let kinds = (tables: table, figures: image, code: raw)
  let shared = cfg.outlines.shared-page
  let previous = none
  for name in cfg.outlines.order {
    if shared and previous == "contents" { pagebreak(weak: true) }
    previous = name
    if name == "contents" {
      table-of-contents(cfg)
    } else if name == "appendices" {
      appendix-list(cfg)
    } else {
      figure-list(kinds.at(name), cfg.outlines.at(name), shared)
    }
  }
}
