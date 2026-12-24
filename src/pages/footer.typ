#import "../state.typ": (
  appendix-group-start, bibliography-heading, footer-text, page-format, section,
  sections,
)
#import "../utils.typ": styled

#let footer-gap-em = 0.2em

/// Select a number position for a page in context.
///
/// - cfg: Document options with resolved page number settings.
/// - sec: Document part at this page.
///
/// Return an alignment, or `none` if this page has no printed number.
#let number-position(cfg, sec) = {
  let opts = cfg.page-numbers
  if sec == sections.cover { return none }
  if sec == sections.front { return opts.front }
  let pos = if sec == sections.back and opts.appendix != auto {
    opts.appendix
  } else { opts.body }
  if pos == opts.chapter-start { return pos }
  let page = here().page()
  let opens = if sec == sections.back {
    query(appendix-group-start).any(m => m.location().page() == page)
  } else {
    query(heading.where(level: 1)).any(h => (
      h.location().page() == page
        and h.at("label", default: none) != bibliography-heading
    ))
  }
  if opens { opts.chapter-start } else { pos }
}

#let page-number(cfg, sec) = text(size: cfg.text.size, numbering(
  page-format(cfg, sec),
  counter(page).get().first(),
))

#let page-header(cfg) = context {
  let sec = section.get()
  let pos = number-position(cfg, sec)
  if pos != none and pos.y == top {
    let x = if pos.x == none { center } else { pos.x }
    let num = page-number(cfg, sec)
    let edge = cfg.page-numbers.edge
    if edge == auto { align(x, num) } else {
      place(top + x, dy: edge, num)
    }
  }
}

#let default-footer(style, pos, it) = {
  let parts = ((left, it.left), (center, it.center), (right, it.right))
  let slots = parts.filter(((_, val)) => val != none)
  if slots.len() == 1 {
    let (x, val) = slots.first()
    align(x, styled(style, val))
  } else if slots.len() > 1 {
    grid(
      columns: (1fr, 1fr, 1fr),
      align: (left, center, right),
      ..parts.map(((_, val)) => [#styled(style, val)]),
    )
  }
  if slots.len() > 0 { v(footer-gap-em) }
  if it.number != none {
    align(if pos.x == none { center } else { pos.x }, it.number)
  }
}

#let page-footer(cfg) = context {
  let sec = section.get()
  if sec == sections.cover { return none }
  set par(first-line-indent: 0pt)

  let pos = number-position(cfg, sec)
  let style = cfg.footer
  let hook = style.remove("render")
  let left = style.remove("left")
  let val = footer-text.get()
  let args = (
    number: if pos != none and pos.y == bottom { page-number(cfg, sec) },
    left: if val == none { left } else { val },
    center: style.remove("center"),
    right: style.remove("right"),
    part: sec,
  )
  let body = if hook == auto { default-footer(style, pos, args) } else {
    hook(args)
  }
  let edge = cfg.page-numbers.edge
  if hook != auto or edge == auto or args.number == none { body } else {
    place(bottom, dy: -edge, block(width: 100%, spacing: 0pt, body))
  }
}
