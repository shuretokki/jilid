TYP_PATHS := (
    "lib.typ " +
    "src " +
    "presets " +
    "tests " +
    "template " +
    "docs " +
    "scripts"
)

# if README.md links to an asset outside these paths, include that asset too.
PACKAGE_FILES := "LICENSE README.md typst.toml thumbnail.png lib.typ src presets template"

# use a sparse checkout of https://github.com/typst/packages.
PACKAGES := env("JILID_PACKAGES", "../typst-packages")

alias fc := check
alias full-check := check
alias fmt := fmt-write
alias t := test

# regenerate thumbnail.png from a template cover
[group("typst")]
[script("bash", "-euo", "pipefail")]
@thumbnail:
    just _render template/main.typ thumbnail.png --pages 1 --ppi 144
    echo "thumbnail.png: $(du -h thumbnail.png | cut -f1)"

# regenerate docs/example.pdf
[group("typst")]
[script("bash", "-euo", "pipefail")]
@example:
    just _render docs/example.typ docs/example.pdf
    echo "docs/example.pdf: $(du -h docs/example.pdf | cut -f1)"

[doc("Preview a file live, with its @preview/jilid import pointed at this checkout")]
[group("typst")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@watch file="template/main.typ":
    just _typst watch "$1"

# draft CHANGELOG.md entries for unreleased commits
[group("release")]
[script("bash", "-euo", "pipefail")]
@changelog:
    git-cliff --unreleased --tag "v$(just _version)" 2>/dev/null

# set a new version in typst.toml and update matching imports and links
[group("release")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@bump version:
    bash scripts/bump.sh "$1"

# publish a GitHub release for a version in typst.toml
[group("release")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@release *flags:
    bash scripts/release.sh "$@"

# test a package from HEAD without touching a packages checkout
[group("release")]
@test-package:
    bash scripts/test-package.sh

# commit a package update to a packages checkout for a pull request
[group("release")]
@package:
    bash scripts/package.sh

# run Jilid's checks
[group("checks")]
typst-check: _example-check docs-check _typst-parallel-checks

# run these after `_example-check` and `docs-check` fill Typst's package cache. parallel downloads of one package can fail.
[parallel]
_typst-parallel-checks: presets-check typst-format-check shellcheck typst-lint test

# regenerate presets/mod.typ from bundled preset files
[group("typst")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@presets mode="write":
    bash scripts/presets.sh "$1"

[private]
@presets-check:
    bash scripts/presets.sh check

# check Typst file formatting
[group("checks")]
@typst-format-check:
    typstyle --check {{ TYP_PATHS }}

# format every .typ file in place
[group("fixes")]
@fmt-write:
    typstyle -i {{ TYP_PATHS }}

# lint Bash scripts
[group("checks")]
[script("bash", "-euo", "pipefail")]
@shellcheck:
    shellcheck scripts/*.sh

# check a package from HEAD with Typst Universe tooling
[group("checks")]
@package-check:
    bash scripts/package-check.sh

# lint test entry points with tinymist
[group("checks")]
@typst-lint:
    just _lint

# check README options and public function descriptions
[group("checks")]
@docs-check:
    bash scripts/docs-check.sh

# compare tests with their reference images using bundled fonts
[group("test")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@test *args:
    tt run --warnings promote "$@"

# accept current output as reference images
[group("test")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@test-update *args:
    tt update --warnings ignore "$@"

# create a test with a starting test.typ
[group("test")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@new-test name:
    bash scripts/new-test.sh "$1"

@_lint:
    bash scripts/_lint.sh

# compile a file with its @preview/jilid import pointed at this checkout
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@_render file output *args:
    just _typst compile "$@"

@_example-check:
    bash scripts/example-check.sh

# run a typst command with its @preview/jilid import pointed at this checkout
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@_typst command *args:
    bash scripts/_typst.sh "$@"

# read a package version from typst.toml
[script("bash", "-euo", "pipefail")]
@_version:
    grep -m1 '^version' typst.toml | cut -d'"' -f2

[doc("Keep README asset links working in published packages.")]
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@_docs ref="":
    if [ -n "$1" ]; then git show "$1:README.md"; else cat README.md; fi |
        awk '{while (match($0, /\]\(docs\/[^)#]*/)) {print substr($0, RSTART + 2, RLENGTH - 2); $0 = substr($0, RSTART + RLENGTH)}}' |
        sort -u

# check Typst Universe package rules
@_validate:
    bash scripts/_validate.sh

# copy package files from HEAD into `dest`
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@_stage dest:
    bash scripts/_stage.sh "$1"

# test a starter document without system fonts to match web app behavior
[positional-arguments]
[script("bash", "-euo", "pipefail")]
@_try-init root:
    bash scripts/_try-init.sh "$1"
