#import "state.typ": footer-text, signature-depth

#import "utils.typ": filled

#let in-signature(body) = {
  signature-depth.update(n => n + 1)
  body
  signature-depth.update(n => n - 1)
}

/// A signature block, with a role, space to sign, a name and an ID.
///
/// jilid keeps this block on one page.
/// Names are bold. Without an ID, jilid keeps an empty line in its place. Names in a row then stay level.
/// To put signatures side by side, give them to `signatures`.
///
/// = Example
///
/// ```
/// #signature(
///   role: [Dosen Pembimbing],
///   name: "Nama Dosen",
///   id: "10000000000000000",
/// )
/// ```
///
/// - role (content, str, none): Role above its signing space, such as Dosen Pembimbing.
/// - name (content, str, none): Name under that space.
/// - id (content, str, none): ID under that name.
/// - id-label (content, str, none): Word before an ID, such as NIP or NIM.
/// - space (length): Height of its signing space.
/// - underline-name (bool): If `true`, jilid underlines this name.
/// - alignment (alignment): Horizontal alignment of this block.
/// -> content
#let signature(
  /// Role above its signing space, such as Dosen Pembimbing.
  role: none,
  /// Name under that space.
  name: none,
  /// ID under that name.
  id: none,
  /// Word before an ID, such as NIP or NIM.
  id-label: "NIP",
  /// Height of its signing space.
  space: 2cm,
  /// If `true`, jilid underlines this name.
  underline-name: false,
  /// Horizontal alignment of this block.
  alignment: center,
) = block(width: 100%, breakable: false, in-signature({
  set align(alignment)
  set par(first-line-indent: 0pt, justify: false)
  if filled(role) { role }
  v(space)
  let lines = ()
  if filled(name) {
    lines.push(text(weight: "bold", if underline-name { underline(name) } else {
      name
    }))
  }
  // keep an empty line without an ID. Names in a row then stay level.
  lines.push(
    if not filled(id) { hide[0] } else if filled(
      id-label,
    ) [#id-label #id] else [#id],
  )
  lines.join(linebreak())
}))

/// Signature blocks in rows, under a header that spans a full line.
///
/// Each row has `columns` signatures, and names in a row are level.
/// jilid centers a last row that has fewer signatures.
/// jilid keeps its header on one page with a first row.
///
/// = Example
///
/// ```
/// #signatures(
///   header: [Kota, 1 Januari 2026 \ Mengetahui,],
///   signature(role: [Dosen], name: "Nama Dosen"),
///   signature(role: [Mahasiswa], name: "Nama Mahasiswa", id-label: "NIM"),
/// )
/// ```
///
/// - header (content, none): Text above a first row, such as a place, a date and "Mengetahui,".
/// - columns (int): Number of signatures in each row.
/// - gutter (length): Space between rows.
/// - items (content): `signature` blocks, in order.
/// -> content
#let signatures(
  /// Text above a first row, such as a place, a date and "Mengetahui,".
  header: none,
  /// Number of signatures in each row.
  columns: 2,
  /// Space between rows.
  gutter: 1cm,
  /// `signature` blocks, in order.
  ..items,
) = {
  assert(
    items.named().len() == 0,
    message: "jilid: unknown argument(s) for `signatures`: "
      + items.named().keys().map(k => "`" + k + "`").join(", ")
      + ".",
  )
  assert(
    type(columns) == int and columns >= 1,
    message: "jilid: `signatures(columns: ..)` must be a positive integer.",
  )
  let rows = items
    .pos()
    .chunks(columns)
    .map(row => grid(columns: (1fr,) * row.len(), align: bottom, ..row))
  if filled(header) {
    let first = if rows.len() > 0 { rows.remove(0) }
    rows.insert(0, block(breakable: false, {
      set par(first-line-indent: 0pt, justify: false)
      align(center, header)
      v(0.5em)
      first
    }))
  }
  in-signature(stack(spacing: gutter, ..rows))
}

/// Changes your footer text from this page on.
///
/// If you give `none`, jilid shows `footer.left` again.
///
/// = Example
///
/// ```
/// #set-footer-text[Bab II Tinjauan Pustaka]
/// ```
///
/// - body (content, str, none): New footer text.
/// -> content
#let set-footer-text(
  /// New footer text.
  body,
) = footer-text.update(body)
