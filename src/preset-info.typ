#import "config.typ": defaults
#import "preset.typ": load-preset, option-at, resolve-options
#import "../presets/mod.typ": registry

#let status-notes = (
  unofficial: [Nobody has compared this preset with a guide yet.],
  guide-based: [A maintainer compared this preset with its guide. No university has reviewed it.],
  endorsed: [A university confirmed this preset in public.],
)

#let place(options) = (
  ("university", "faculty")
    .map(key => options.at(key, default: none))
    .filter(name => name != none)
    .join[, ]
)

#let guide(meta) = {
  let label = if meta.guide-year == none [link] else [#meta.guide-year]
  if meta.guide-url == none { label } else { link(meta.guide-url, label) }
}

#let show-length(len) = {
  if len.em != 0 { return raw(repr(len)) }
  let pt = calc.round(len.abs.pt(), digits: 2)
  if calc.fract(pt) == 0 { return raw(str(pt) + "pt") }
  raw(str(calc.round(len.abs.cm(), digits: 2)) + "cm")
}

#let show-value(val) = {
  if type(val) == length { show-length(val) } else if type(val) == function {
    [custom function]
  } else if type(val) == content { val } else if type(val) == array {
    val.map(show-value).join[, ]
  } else if type(val) == dictionary {
    val.pairs().map(((key, v)) => [#key: #show-value(v)]).join[, ]
  } else { raw(repr(val)) }
}

// a locked group stays whole because its lock covers every key in it.
#let option-paths(options, locks) = {
  let walk(path, val) = {
    let nested = type(val) == dictionary and path.split(".").first() in defaults
    if not nested or path in locks { return (path,) }
    val.pairs().map(((key, v)) => walk(path + "." + key, v)).flatten()
  }
  options.pairs().map(((key, val)) => walk(key, val)).flatten()
}

#let info-table(columns, ..cells) = table(
  columns: columns,
  align: left,
  inset: (x: 5pt, y: 4pt),
  stroke: (x, y) => (bottom: if y == 0 { 0.8pt } else { 0.3pt + gray }),
  ..cells
)

#let info-block(body) = {
  set text(size: 10pt)
  set par(first-line-indent: 0pt, justify: false, leading: 0.6em, spacing: 1em)
  body
}

/// A table of every preset that comes with jilid.
///
/// Use it in a draft to find a name for your `preset` option.
///
/// = Example
///
/// ```
/// #preset-list()
/// ```
///
/// -> content
#let preset-list() = info-block(info-table(
  (auto, 1fr, auto, auto),
  table.header[*Name*][*For*][*Guide*][*Status*],
  ..for (name, entry) in registry {
    let newer = entry.meta.at("replaced-by", default: none)
    (
      raw(name),
      place(entry.options),
      guide(entry.meta),
      entry.meta.status + if newer != none [, replaced by #raw(newer)],
    )
  },
))

/// What a preset sets, which rules it locks and what you still fill in.
///
/// Use it in a draft and delete it before you submit.
///
/// = Example
///
/// ```
/// #preset-info("iain-curup-2023")
/// ```
///
/// - preset (str, dictionary): A bundled name or a local preset dictionary.
/// -> content
#let preset-info(
  /// A bundled name or a local preset dictionary.
  preset,
) = {
  let (meta, options, locks) = load-preset(preset, registry)
  let resolved = resolve-options(preset, registry, (:))
  let order = if resolved.cover == none { () } else { resolved.cover.order }
  let blanks = order.filter(name => (
    type(name) == str and name in defaults.cover.order and name not in options
  ))
  let editable = option-paths(options, locks).filter(path => path not in locks)

  info-block({
    text(size: 14pt, weight: "bold", meta.name)
    parbreak()
    place(options)
    if (
      (meta.guide-year, meta.guide-url) != (none, none)
    ) [ \ Guide: #guide(meta)]
    [ \ Status: #meta.status. #status-notes.at(meta.status)]
    let newer = meta.at("replaced-by", default: none)
    if (
      newer != none
    ) [ \ Replaced by #raw(newer). Ask your campus which guide you follow.]
    if blanks.len() > 0 [

      *Fill in yourself.* Your cover prints #blanks.map(raw).join[, ]. jilid skips any you leave out.
    ]
    if locks.len() > 0 [

      *Locked by this guide.* To change one, set it and add its name to `override`, such as #raw("override: (" + repr(locks.keys().first()) + ",)").

      #info-table(
        (auto, auto, 1fr, auto),
        table.header[*Option*][*Value*][*Reason*][*Page*],
        ..for (path, lock) in locks {
          (
            raw(path),
            show-value(option-at(options, path)),
            lock.reason,
            str(lock.page),
          )
        },
      )
    ]
    if editable.len() > 0 [

      *Free to change.* A dot means a group: write `chapter.size` as `chapter: (size: 14pt)`. Options outside this list keep jilid's defaults, and you can change those too.

      #info-table(
        (auto, 1fr),
        table.header[*Option*][*Value*],
        ..for path in editable {
          (raw(path), show-value(option-at(options, path)))
        },
      )
    ]
  })
}
