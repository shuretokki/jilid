#import "config.typ": defaults, merge
#import "labels.typ": strings
#import "validate.typ": check-args, check-replaced-cover-options

#let not-set = () => none
#let scalar-defaults = (
  lang: "id",
  paper: "a4",
  margin: "digital",
  university: "",
  faculty: "",
)
#let installed-version = toml("../typst.toml").package.version
#let parse-version(s) = version(s.split(".").map(int))

#let find-preset-name(name, registry) = {
  let names = registry.keys().sorted()
  if name in registry { return name }
  if not name.ends-with(regex("-[0-9]{4}$")) {
    let hits = names.filter(k => (
      k.starts-with(name + "-")
        and k.slice(name.len() + 1).match(regex("^[0-9]{4}$")) != none
    ))
    if hits.len() > 0 { return hits.last() }
  }
  let choices = if names.len() == 0 {
    " No presets are bundled."
  } else {
    " Available presets: " + names.map(repr).join(", ") + "."
  }
  assert(false, message: "jilid: unknown preset " + repr(name) + "." + choices)
}

/// Load a preset and check its metadata and version requirement.
///
/// - preset: A bundled name or local dictionary.
/// - registry: Bundled presets by name.
///
/// Returns a preset dictionary. Local presets have status `unofficial`.
#let load-preset(preset, registry) = {
  let bundled = type(preset) == str
  let key = if bundled { find-preset-name(preset, registry) }
  let entry = if bundled { registry.at(key) } else { preset }
  let meta = if type(entry) == dictionary { entry.at("meta", default: none) }
  let label = if type(meta) == dictionary { meta.at("name", default: none) }
  let name = if bundled { key } else if type(label) == str { label } else {
    "local"
  }
  let msg = "jilid: preset " + repr(name) + " "
  assert(type(entry) == dictionary, message: msg + "must be a dictionary.")
  let keys = ("meta", "options", "locks")
  for key in entry.keys() {
    assert(key in keys, message: msg + "has unknown key `" + key + "`.")
  }
  for key in keys {
    assert(
      type(entry.at(key, default: none)) == dictionary,
      message: msg + "requires a `" + key + "` dictionary.",
    )
  }
  for key in ("name", "guide-url", "guide-year", "contributor", "min-version") {
    assert(key in meta, message: msg + "requires `meta." + key + "`.")
  }
  assert(
    type(meta.name) == str,
    message: msg + "requires a string `meta.name`.",
  )
  if bundled {
    assert(
      type(meta.at("status", default: none)) == str,
      message: msg + "requires a string `meta.status`.",
    )
  } else {
    meta.insert("status", "unofficial")
  }
  let min = meta.min-version
  assert(
    type(min) == str and min.match(regex("^[0-9]+[.][0-9]+[.][0-9]+$")) != none,
    message: msg + "requires `meta.min-version` in `major.minor.patch` format.",
  )
  assert(
    parse-version(min) <= parse-version(installed-version),
    message: msg
      + "requires Jilid "
      + min
      + ". Installed version is "
      + installed-version
      + ".",
  )
  entry + (meta: meta)
}

#let option-at(options, path) = {
  for key in path.split(".") {
    if key == "" or type(options) != dictionary or key not in options {
      return not-set
    }
    options = options.at(key)
  }
  options
}

#let check-locks(locks, unlock, options, base, resolved, source) = {
  for path in unlock {
    assert(path in locks, message: "jilid: no preset lock for `" + path + "`.")
  }
  for (path, lock) in locks {
    let msg = "jilid: " + source + " lock `" + path + "` "
    assert(
      option-at(options, path) != not-set,
      message: msg + "has no value in preset options.",
    )
    assert(
      type(lock) == dictionary
        and type(lock.at("reason", default: none)) == str
        and type(lock.at("page", default: none)) == int,
      message: msg + "requires a `reason` string and a `page` number.",
    )
    assert(
      path in unlock or option-at(base, path) == option-at(resolved, path),
      message: "jilid: "
        + source
        + " locks `"
        + path
        + "`. "
        + lock.reason
        + " (Guide page "
        + str(lock.page)
        + "). Add `unlock: ("
        + repr(path)
        + ",)` to allow this override.",
    )
  }
}

/// Apply preset options before explicit arguments.
///
/// - preset: A bundled name, local dictionary, or `none` for defaults.
/// - registry: Bundled presets by name.
/// - user: Explicit options and `not-set` markers for omitted scalar options.
/// - unlock: Paths selected for lock overrides.
///
/// Returns option groups, scalar options, and label overrides.
#let resolve-options(preset, registry, user, unlock: ()) = {
  assert(
    type(unlock) == array and unlock.all(path => type(path) == str),
    message: "jilid: `unlock` must be an array of option paths.",
  )
  let cfg = defaults
  let scalars = scalar-defaults
  let labels = (:)
  let locks = (:)
  let options = (:)
  let source = none
  if preset != none {
    let entry = load-preset(preset, registry)
    options = entry.options
    locks = entry.locks
    source = "preset " + repr(entry.meta.name)
    check-replaced-cover-options(options, source: source)
    let msg = "jilid: " + source + " "
    let groups = options
    labels = groups.remove("labels", default: (:))
    assert(
      type(labels) == dictionary,
      message: msg + "requires a `labels` dictionary.",
    )
    for key in labels.keys() {
      assert(
        key in strings,
        message: msg + "has unknown option `labels." + key + "`.",
      )
    }
    for (key, val) in scalar-defaults {
      scalars.insert(key, groups.remove(key, default: val))
    }
    check-args(margin: scalars.margin)
    assert(
      type(scalars.lang) == str,
      message: msg + "requires a string `lang`.",
    )
    cfg = merge(defaults, groups, source: source)
  }

  check-replaced-cover-options(user)
  if user.at("cover", default: none) == defaults.cover {
    let _ = user.remove("cover")
  }
  let base = cfg + scalars + (labels: labels)
  let given = user.remove("labels", default: (:))
  if preset == none or labels.len() == 0 {
    labels = given
  } else if given != () {
    assert(
      type(given) == dictionary,
      message: "jilid: `labels` must be a dictionary.",
    )
    labels += given
  }
  for key in scalar-defaults.keys() {
    let val = user.remove(key, default: not-set)
    if val != not-set { scalars.insert(key, val) }
  }
  let out = merge(cfg, user) + scalars + (labels: labels)
  check-locks(locks, unlock, options, base, out, source)
  out
}
