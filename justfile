set default-list := true
set shell := ["bash", "-euo", "pipefail", "-c"]

# https://typst.app
typst := require("typst")
# https://github.com/typstyle-rs/typstyle
typstyle := require("typstyle")
# https://github.com/Myriad-Dreamin/tinymist
tinymist := require("tinymist")
# https://github.com/typst-community/tytanic
tt := require("tt")
# https://git-cliff.org
git-cliff := require("git-cliff")
# https://cli.github.com
gh := require("gh")

TYP_PATHS := (
    "lib.typ " +
    "src " +
    "presets " +
    "tests " +
    "template " +
    "docs " +
    "scripts"
)

# add assets outside these paths only if README.md links to them.
PACKAGE_FILES := "LICENSE README.md typst.toml thumbnail.png lib.typ src presets template"

# A sparse checkout of https://github.com/typst/packages.
PACKAGES := env("JILID_PACKAGES", "../typst-packages")

# Regenerate thumbnail.png from the template cover
@thumbnail:
    just _render template/main.typ thumbnail.png --pages 1 --ppi 144
    echo "thumbnail.png: $(du -h thumbnail.png | cut -f1)"

# Regenerate docs/example.pdf
@example:
    just _render docs/example.typ docs/example.pdf
    echo "docs/example.pdf: $(du -h docs/example.pdf | cut -f1)"

[doc("Preview a file live, with its @preview/jilid import pointed at this checkout")]
@watch file="template/main.typ":
    just _typst watch {{ quote(file) }}

# Draft CHANGELOG.md entries for commits since the last tag.
[group("release")]
@changelog:
    git-cliff --unreleased --tag "v$(just _version)" 2>/dev/null

# Set a new version in typst.toml and in every import and link that names it
[group("release")]
@bump version:
    bash scripts/bump.sh {{ quote(version) }}

# Publish a GitHub release for the version in typst.toml.
[group("release")]
@release *flags:
    bash scripts/release.sh {{ flags }}

# Test a package from HEAD without touching the packages repository.
[group("release")]
@test-package:
    PACKAGE_FILES={{ quote(PACKAGE_FILES) }} bash scripts/test-package.sh

# Commit a package update to the packages repository for a pull request.
[group("release")]
@package:
    PACKAGE_FILES={{ quote(PACKAGE_FILES) }} PACKAGES={{ quote(PACKAGES) }} bash scripts/package.sh

# Run every check: format, lint, docs and tests
[group("checks")]
@full-check:
    just _run-with-status presets-check
    just _run-with-status fmt-check
    just _run-with-status shellcheck
    just _run-with-status typos
    just _run-with-status lint
    just _run-with-status docs-check
    just _run-with-status _example-check
    just _run-with-status test
    echo ""
    echo "All checks passed."
alias check := full-check
alias fc := full-check

# regenerate presets/mod.typ from bundled preset files.
@presets mode="write":
    bash scripts/presets.sh {{ quote(mode) }}

[private]
@presets-check:
    just presets check

# Lint specifications under docs/specscore
[group("checks")]
specscore-lint:
    specscore --no-telemetry spec lint --project docs/specscore

# Check that every .typ file is typstyle-formatted
[group("checks")]
@fmt-check:
    typstyle --check {{ TYP_PATHS }}

# Format every .typ file in place
[group("checks")]
@fmt-write:
    typstyle -i {{ TYP_PATHS }}
alias fmt := fmt-write

# Lint Bash scripts
[group("checks")]
@shellcheck:
    shellcheck scripts/*.sh

# Check English spelling
[group("checks")]
@typos:
    typos --hidden README.md CONTRIBUTING.md CHANGELOG.md justfile flake.nix scripts src .github

# Check links in Markdown files
[group("checks")]
@links:
    git ls-files -z -- '*.md' ':!.beads/**' ':!docs/specscore/**' | xargs -0 lychee --accept '200..=299,429' --

# Check a package from HEAD with Typst Universe tooling
[group("checks")]
@package-check:
    bash scripts/package-check.sh

# Lint test entrypoints with tinymist
[group("checks")]
@lint:
    just _lint

# Check that the README lists every option of each option group
[group("checks")]
@docs-check:
    bash scripts/docs-check.sh

# Compare tests with their reference images, with only the bundled fonts
[group("test")]
@test *args:
    tt run --warnings promote {{ args }}
alias t := test

# Accept current output as reference images
[group("test")]
@test-update *args:
    tt update --warnings ignore {{ args }}
alias update := test-update

# Create a test with a starting test.typ
[group("test")]
@new-test name:
    bash scripts/new-test.sh {{ quote(name) }}

# Run a recipe with a status line before and after
@_run-with-status recipe *args:
    echo ""
    echo "→ {{ recipe }}"
    just {{ recipe }} {{ args }}
    echo "✓ {{ recipe }}"

# only tytanic provides `catch` for compile-only tests.
@_lint:
    bash scripts/_lint.sh

# Compile a file with its @preview/jilid import pointed at this checkout.
[positional-arguments]
@_render file output *args:
    just _typst compile "$@"

@_example-check:
    bash scripts/example-check.sh

# Run a typst command with the @preview/jilid import pointed at this checkout.
[positional-arguments]
@_typst command *args:
    bash scripts/_typst.sh "$@"

# The version in typst.toml.
@_version:
    grep -m1 '^version' typst.toml | cut -d'"' -f2

[doc("Keep README asset links working in the published package.")]
@_docs ref="":
    if [ -n {{ quote(ref) }} ]; then git show {{ quote(ref + ":README.md") }}; else cat README.md; fi | awk '{while (match($0, /\]\(docs\/[^)#]*/)) {print substr($0, RSTART + 2, RLENGTH - 2); $0 = substr($0, RSTART + RLENGTH)}}' | sort -u

# Check the rules that Typst Universe reviewers check in a pull request.
@_validate:
    PACKAGE_FILES={{ quote(PACKAGE_FILES) }} bash scripts/_validate.sh

# Copy the package files of HEAD into `dest`.
@_stage dest:
    PACKAGE_FILES={{ quote(PACKAGE_FILES) }} bash scripts/_stage.sh {{ quote(dest) }}

# Test the starter document without system fonts to match web app behavior.
@_try-init root:
    bash scripts/_try-init.sh {{ quote(root) }}
