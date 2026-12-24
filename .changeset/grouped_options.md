---
default: major
---

# Options are grouped by what they change on a page

Each group holds every setting for one thing, including its printed words. Replaced 0.2 options stop with an error that names their replacement.

- `cover` has one block per argument, and `cover.order` sets page order.
- `chapter`, `section`, `subsection`, `subsubsection`, and `appendix` replace `headings`, `numbering`, and their labels.
- `page-numbers`, `table`, `figure`, `caption`, `link`, and `list` replace settings from `typography`, `paragraph`, and `footer`.
- `labels` and `include-cover` are gone. Set words in their own group, and hide a cover with `cover: none`.
- Lecturer names are bold, and cover detail values print in bold capitals.
- A cover taller than one page stops with an error.

See "Migrating from 0.2" in `README.md` for every replaced name.
