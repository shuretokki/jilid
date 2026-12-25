#import "state.typ": appendix-group-start, page-label, section, sections
#import "rules/text.typ": para-rules
#import "pages/breaks.typ": opening-break
#import "pages/outlines.typ": outline-entry-rules, outlines

#let check-body(body, fn) = {
  let children = if body.has("children") { body.children } else { (body,) }
  for c in children {
    if (
      c.func() == heading
        and c.at("level", default: auto) in (auto, 1)
        and c.at("depth", default: 1) == 1
    ) {
      panic(
        "jilid: use `title:` instead of `=` in `"
          + fn
          + "`, e.g. `#"
          + fn
          + "(title: [Judul])[..]`.",
      )
    }
  }
}

#let check-removed(args, fn) = {
  let named = args.named().keys()
  if named.len() > 0 {
    panic(
      "jilid: `"
        + fn
        + "` takes only `title:` since 0.2, remove "
        + named.map(k => "`" + k + "`").join(", ")
        + ". See \"Migrating from 0.1\" in the README.",
    )
  }
}

/// A front matter page, such as Kata Pengantar or Abstrak.
///
/// Front matter comes before a table of contents.
/// jilid puts each `frontmatter` page there, in your writing order.
/// You can write them anywhere in your file.
/// For a heading inside this page, use `==` or deeper.
/// If you write a `=` heading inside, jilid stops with an error.
///
/// = Example
///
/// ```
/// #frontmatter(title: [Kata Pengantar])[
///   Puji syukur ...
/// ]
/// ```
///
/// ```
/// #frontmatter(title: [Abstrak], label: <abstrak>)[
///   Abstrak ...
/// ]
/// ```
///
/// - title (content, str, none): Page title. jilid shows it like a chapter title, centered and without a number.
/// - label (label, none): A label that you can refer to with `@`, such as `<abstrak>`. jilid shows that reference as a title and its page, such as "Abstrak (halaman ii)". It needs a `title`.
/// - removed (arguments): Arguments that jilid 0.2 removed: `numbering`, `start-page` and `outlined`. If you give one of them, jilid stops with an error that tells you what changed.
/// - body (content): Text of this page.
/// -> content
#let frontmatter(
  /// Page title. jilid shows it like a chapter title, centered and without a number.
  title: none,
  /// A label that you can refer to with `@`, such as `<abstrak>`. It needs a `title`.
  label: none,
  /// Arguments that jilid 0.2 removed. If you give one, jilid stops with an error.
  ..removed,
  /// Text of this page.
  body,
) = {
  check-removed(removed, "frontmatter")
  check-body(body, "frontmatter")
  assert(
    label == none or type(label) == std.label,
    message: "jilid: `frontmatter(label: ..)` must be a label, e.g. `label: <abstrak>`.",
  )
  assert(
    label == none or title != none,
    message: "jilid: `frontmatter(label: ..)` needs a `title`.",
  )
  [#metadata((
    kind: sections.front,
    title: title,
    label: label,
    body: body,
  )) <jilid-matter>]
}

/// An appendix page, such as Lampiran 1.
///
/// jilid puts every appendix after your bibliography, in your writing order.
/// You can write them anywhere in your file.
/// jilid numbers each appendix by its place in that order.
/// Figures, tables and equations inside get their appendix number, such as Gambar L1.2.
/// For a heading inside this appendix, use `==` or deeper.
/// If you write a `=` heading inside, jilid stops with an error.
///
/// = Example
///
/// ```
/// #appendix(title: [Kuesioner], label: <kuesioner>)[
///   Daftar pertanyaan ...
/// ]
///
/// Lihat @kuesioner.
/// ```
///
/// - title (content, str, none): Appendix title. jilid shows it after its number, such as "Lampiran 1. Kuesioner".
/// - label (label, none): A label that you can refer to with `@`, such as `<kuesioner>`.
/// - body (content): Text of this appendix.
/// -> content
#let appendix(
  /// Appendix title. jilid shows it after its number.
  title: none,
  /// A label that you can refer to with `@`, such as `<kuesioner>`.
  label: none,
  /// Text of this appendix.
  body,
) = {
  assert(
    label == none or type(label) == std.label,
    message: "jilid: `appendix(label: ..)` must be a label, e.g. `label: <kuesioner>`.",
  )
  check-body(body, "appendix")
  [#metadata((
    kind: sections.back,
    title: title,
    label: label,
    body: body,
  )) <jilid-matter>]
}

/// Report an error that directs callers to `appendix`.
#let appendices(..args) = panic(
  "jilid: `appendices` is `appendix(title: [..])[..]` since 0.2, one call per appendix. See \"Migrating from 0.1\" in the README.",
)

#let blocks-of(kind) = query(<jilid-matter>).filter(m => m.value.kind == kind)

#let render-frontmatter(cfg, m) = {
  let v = m.value
  let title = if v.title != none { heading(level: 1, numbering: none, v.title) }
  if v.label != none { title = [#title#v.label] }
  let body = {
    set figure(outlined: false)
    set heading(numbering: none)
    v.body
  }
  para-rules(cfg, title + body)
}

#let render-appendix(cfg, m, n) = {
  let v = m.value
  let title = heading(level: 1, if v.title == none [] else { v.title })
  let prefix = if cfg.appendix.numbering != none {
    [#cfg.appendix.short-label#numbering(cfg.appendix.numbering, n).]
  }
  let body = {
    set figure(outlined: false, numbering: x => [#prefix#x])
    set math.equation(numbering: x => [(#prefix#x)])
    set heading(numbering: none)
    v.body
  }
  para-rules(cfg, if v.label != none [#title#v.label#body] else [#title#body])
}

#let flow(cfg, body) = {
  section.update(sections.front)
  counter(page).update(1)

  show: outline-entry-rules.with(cfg)

  [#metadata(none) <jilid-section-front>]
  context {
    for m in blocks-of(sections.front) {
      render-frontmatter(cfg, m)
      pagebreak(weak: true)
    }
  }

  outlines(cfg)

  [#metadata(none) <jilid-marker-front-end>]
  opening-break(cfg)
  section.update(sections.main)
  counter(page).update(1)
  counter(heading).update(0)
  [#metadata(none) <jilid-section-body>]
  body

  context {
    let back = blocks-of(sections.back)
    if back.len() > 0 {
      opening-break(cfg)

      if cfg.page-numbers.appendix-count == "front" {
        let end-marker = query(<jilid-marker-front-end>).first()
        let val = counter(page).at(end-marker.location()).first()
        let main = query(<jilid-section-body>).first().location().page()
        counter(page).update(val + main - end-marker.location().page())
      }

      section.update(sections.back)
      [#metadata(none)#appendix-group-start]
      if cfg.appendix.group-title != none {
        heading(
          level: 1,
          numbering: none,
          outlined: true,
        )[#cfg.appendix.group-title]
      }
      [#metadata(none) <jilid-appendices-start>]
      counter(heading).update(0)

      for (i, m) in back.enumerate() { render-appendix(cfg, m, i + 1) }
    }
  }

  // external tools read these first pages with `typst eval 'query(<jilid-pages>)' --in doc.typ`.
  context {
    let start(lbl) = {
      let q = query(lbl)
      if q.len() > 0 {
        let loc = q.first().location()
        (idx: counter(page).at(loc).first(), display: page-label(cfg, loc))
      }
    }
    [#metadata((
      front: start(<jilid-section-front>),
      body: start(<jilid-section-body>),
      back: start(appendix-group-start),
    )) <jilid-pages>]
  }
}
