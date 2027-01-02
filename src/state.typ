#let sections = (cover: "cover", front: "front", main: "main", back: "back")
#let section = state("jilid-section", sections.front)
#let appendix-group-start = <jilid-section-back>

/// Tell whether an appendix group title has its own page.
///
/// - cfg: Document options.
///
/// Return false if no group title is set.
#let has-divider(cfg) = (
  cfg.appendix.divider-page and cfg.appendix.group-title != none
)

#let bibliography-start = <jilid-bibliography-start>

// `none` falls back to `footer.left`
#let footer-text = state("jilid-footer-text", none)
#let signature-depth = state("jilid-signature-depth", 0)

#let page-format(cfg, sec) = {
  if (
    sec == sections.main
      or (sec == sections.back and cfg.page-numbers.appendix-count == "body")
  ) {
    "1"
  } else {
    cfg.page-numbers.front-numbering
  }
}

/// Find numbered openings up to and including a physical page.
///
/// - sec: Main text or appendices.
/// - physical: One-based page index in PDF order.
///
/// Return headings in document order, or an empty array before any opening.
#let chapter-starts(sec, physical) = query(heading.where(level: 1)).filter(
  h => (
    h.numbering != none
      and h.location().page() <= physical
      and section.at(h.location()) == sec
  ),
)

/// Format a page consistently in outlines, references and running text.
///
/// - cfg: Resolved document options.
/// - loc: Location on a physical page.
/// - sec: Section at that location, or current section for running text.
///
/// Return a page label with any chapter or appendix prefix.
#let page-label(cfg, loc, sec: auto) = {
  if sec == auto { sec = section.at(loc) }
  let physical = loc.page()
  if cfg.page-numbers.by-chapter and sec in (sections.main, sections.back) {
    if sec == sections.main {
      let refs = query(bibliography-start)
      if refs.len() > 0 {
        let first = refs.first().location().page()
        if physical >= first { return str(physical - first + 1) }
      }
    }
    let starts = chapter-starts(sec, physical)
    if starts.len() > 0 {
      let first = starts.last().location().page()
      let prefix = if sec == sections.back {
        [#cfg.appendix.short-label#starts.len()]
      } else { numbering("I", starts.len()) }
      return [#(prefix)-#(physical - first + 1)]
    }
  }
  numbering(page-format(cfg, sec), counter(page).at(loc).first())
}
