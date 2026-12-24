#let cover-labels = (
  id: (
    "course.label": "Mata Kuliah :",
    "lecturers.label": "Dosen Pengampu :",
    "lecturers.id-label": "NIP",
    "students.label": [Disusun oleh :],
    "students.id-label": "NIM",
    "faculty.label": "FAKULTAS",
    "department.label": "JURUSAN",
    "program.label": "PROGRAM STUDI",
  ),
  en: (
    "course.label": "Course :",
    "lecturers.label": "Lecturer :",
    "lecturers.id-label": "NIP",
    "students.label": "Prepared by :",
    "students.id-label": "NIM",
    "faculty.label": "FACULTY OF",
    "department.label": "DEPARTMENT OF",
    "program.label": "STUDY PROGRAM OF",
  ),
)

#let strings = (
  toc: (id: [DAFTAR ISI], en: [TABLE OF CONTENTS]),
  lof: (id: [DAFTAR GAMBAR], en: [LIST OF FIGURES]),
  lot: (id: [DAFTAR TABEL], en: [LIST OF TABLES]),
  loc: (id: [DAFTAR KODE], en: [LIST OF CODES]),
  appendix-list: (id: [DAFTAR LAMPIRAN], en: [LIST OF APPENDICES]),
  bibliography: (id: [DAFTAR PUSTAKA], en: [BIBLIOGRAPHY]),
  figure: (id: "Gambar", en: "Figure"),
  table: (id: "Tabel", en: "Table"),
  equation: (id: "Persamaan", en: "Equation"),
  page: (id: "halaman", en: "page"),
)

#let group-labels = (
  id: (
    "chapter.label": "BAB",
    "section.label": "Bagian",
    "appendix.label": "Lampiran",
    "appendix.short-label": "L",
    "appendix.group-title": [LAMPIRAN-LAMPIRAN],
    "code.label": "Kode",
  ),
  en: (
    "chapter.label": "CHAPTER",
    "section.label": "Section",
    "appendix.label": "Appendix",
    "appendix.short-label": "A",
    "appendix.group-title": [APPENDICES],
    "code.label": "Code",
  ),
)

#let resolve(cfg, overrides) = {
  let lang = cfg.lang
  let out = (:)
  let missing = ()
  for (key, entry) in strings {
    if lang in entry { out.insert(key, entry.at(lang)) } else {
      if key not in overrides { missing.push("labels." + key) }
    }
  }
  for (key, value) in overrides {
    assert(
      key in strings,
      message: "jilid: unknown `labels` key `"
        + key
        + "`. Valid keys: "
        + strings.keys().map(k => "`" + k + "`").join(", ")
        + ".",
    )
    assert(
      type(value) != dictionary,
      message: "jilid: `labels."
        + key
        + "` takes the text itself, e.g. `labels: ("
        + key
        + ": [..])`, not a dictionary of languages.",
    )
    out.insert(key, value)
  }
  let words = group-labels.at(lang, default: (:))
  for path in group-labels.en.keys() {
    let (group, key) = path.split(".")
    let opts = cfg.at(group)
    if opts.at(key) != auto { continue }
    if path not in words { missing.push(path) } else {
      opts.insert(key, words.at(path))
      cfg.insert(group, opts)
    }
  }
  assert(
    missing.len() == 0,
    message: "jilid: language `"
      + lang
      + "` is not built in (built in: `id`, `en`). Set values for: "
      + missing.map(k => "`" + k + "`").join(", ")
      + ".",
  )
  cfg + (t: out)
}
