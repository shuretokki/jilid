---
default: major
---

# Options are grouped by what they change on a page

Each group holds every setting for one thing, including its printed words. Replaced 0.2 options stop with an error that names their replacement.

- `cover` has one block per argument, and `cover.order` sets page order.
- `chapter`, `section`, `subsection`, `subsubsection`, and `appendix` replace `headings`, `numbering`, and their labels.
- `page-numbers`, `table`, `figure`, `caption`, `link`, `list`, and `references` replace settings from `typography`, `paragraph`, and `footer`.
- `labels` and `include-cover` are gone. Set words in their own group, and hide a cover with `cover: none`.

Some default looks change too:

- Covers have more space between blocks. Lecturer names are bold. Cover detail values print in bold capitals, and their labels in regular weight.
- Cover IDs print without NIP or NIM. Bring them back with `lecturers: (id-label: auto)` and `students: (id-label: auto)` inside `cover`.
- Footer text and page number share one row when there is room.
- A cover taller than one page stops with an error.

See "Migrating from 0.2" in `README.md` for every replaced name.
