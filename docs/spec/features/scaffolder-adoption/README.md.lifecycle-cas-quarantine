---
format: https://specscore.md/feature-specification
status: In Review
---

# Feature: Scaffolder adoption

> [SpecScore.**Studio**](https://specscore.studio): | [Explore](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/scaffolder-adoption?op=explore) | [Edit](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/scaffolder-adoption?op=edit) | [Ask question](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/scaffolder-adoption?op=ask) | [Request change](https://specscore.studio/app/github.com/shuretokki/jilid/spec/features/scaffolder-adoption?op=request-change) |
**Status:** In Review
**Source Ideas:** —

## Summary

Use shared project tooling and keep Jilid's Typst workflows available.

## Problem

Shared and Jilid-specific configs define overlapping checks, recipe names, and contributor instructions.
Duplicated tooling makes each Copier update harder to merge.

## Behavior

- Shared Just recipes SHALL own common checks and Copier updates. Imported recipes SHALL provide Jilid's Typst checks and commands.
- Nix and mise SHALL provide Jilid's toolchain for their supported platforms.
- CI SHALL retain `Project checks`, `Specification checks`, and `Package checks` as job names.
- SpecScore SHALL use `docs/` as its project root. GitHub SHALL surface a single contributor guide.
- Package staging SHALL retain its existing file list and README asset discovery.

## Acceptance Criteria

### Local checks

- **WHEN** a contributor runs `just check` with a supported toolchain.
- **THEN** shared checks and Jilid's formatting, lint, docs, example, preset and visual tests run.

### CI

- **WHEN** a pull request runs CI.
- **THEN** each required job appears with its existing name, and shared spelling and link jobs cover their respective checks.

### Staging

- **WHEN** a maintainer stages a package from `HEAD`.
- **THEN** staged paths match Jilid's existing package file list and README asset links.

## Open Questions

None at this time.

---

This document follows <https://specscore.md/feature-specification>.
