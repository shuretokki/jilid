# Contributing to jilid

## Proposing a change

Run `just check` from the project root after [setting up the tools](#tools).

1. [Fork](https://docs.github.com/en/get-started/quickstart/fork-a-repo) the repository and clone your fork.
2. Create a branch from the default branch. Name it after the change, for example `fix/broken-link`.
3. Make one logical change per commit. Run the checks before pushing your branch.
4. Open a pull request, fill in the template, and link the issue it closes.

| Task | Edit |
| --- | --- |
| Change application code | Source files, for example under `src/` |
| Add or update tests | The project's test directory, for example `test/` or `tests/` |
| Add a recipe | `justfile`, `.config/just/typst.just` for Typst recipes, or `.config/just/pm.just` for management recipes |
| Add a tool or package | `nix/packages.nix` and `.config/mise.toml` |
| Change a check | `justfile` and `.github/workflows/checks.yml` |
| Add your university | `presets/`, as described in [University presets](../docs/presets.md) |
| Change a spec | `docs/spec/` |

Edit the source files for generated output. Update lockfiles through their tools.
Keep generated build output, local files and secrets out of commits.

By taking part, you agree to follow the [code of conduct](./CODE_OF_CONDUCT.md).
Report a security problem as described in the [security policy](./SECURITY.md), not in a public issue.

## Reporting a problem or an idea

1. Search the existing issues first.
2. Open a new issue and pick the form that fits: bug report, feature request, documentation request or campus preset request.
3. Fill in each field. Maintainers can act faster on a report that has steps to reproduce.

## Commit messages and pull request titles

Use [Conventional Commits](https://www.conventionalcommits.org/): `type(scope): summary`.
Write the summary in the imperative, in lower case, in 72 characters or fewer.
Mark a breaking change with `!`, for example `feat!: drop the old option`.

## Review

Maintainers review in the pull request thread.
Push follow-up commits to the same branch. Do not open a second pull request for the same change.
A pull request merges as one squashed commit once the required checks pass.

## Working on the project

### Tools

Without Nix, use the project's mise pins when available. Otherwise, install the tools listed in `nix/packages.nix`.
Run `just check` with the tools on `PATH`.
Native Windows requires PowerShell 7 to run Just recipes.
Install the pinned tools with `mise install` and run recipes through `mise exec -- just`.
Run `mise exec -- just check` from PowerShell.
Git hooks load the pinned tools through mise when it is on `PATH`. Otherwise, they use `prek` directly, including from a Nix shell.

With Nix, enter `nix develop` and run `just check` there.
If you use nix-direnv, run `direnv allow` once to enter the shell automatically.

### Windows

- To install PowerShell 7 system-wide, run `winget install Microsoft.PowerShell`.
- Put Git for Windows Bash on `PATH` for Jilid's Bash scripts.
- Run `mise exec -- just drift` to compare installed tools with the pins. Major or minor version mismatches fail. Patch mismatches warn.
- Command recipes use PowerShell on Windows and Bash elsewhere.
- Keep `.gitattributes` in place. It sets LF for text by default and CRLF for `.bat`, `.cmd` and `.ps1` checkouts.
- `just` on PowerShell cannot use `set positional-arguments`.
- `mise` npm tools need mise 2026.11.3 or newer.

### After rendering a new project

Run `git init` in the new project before initializing the integrations.
On native Windows, use `mise exec -- just` for the Just commands below.

Run `just pm init` to set up Beads and initialize SpecScore under `docs/`.

### Local checks

- `just check` runs the project checks in parallel.
- `just lint` checks text, YAML and recipes. On Linux and macOS, it also checks Nix files.
- `just actions` runs actionlint, zizmor and pinact.
- `just links` checks links offline by default.
- `just reuse` checks licence metadata separately from `just check`.

`just lint` uses just-lsp 0.12.0 or newer to analyze recipes. It uses just-shellcheck and ShellCheck to lint shell code in recipes, including imports and modules.
On native Windows, use WSL or CI to run nixfmt, statix and deadnix on Nix files.
Run `nix flake update nixpkgs` to refresh an older dev shell.

### Git hooks

Run `just hooks` to install the project's prek hooks. The pre-commit hook runs REUSE, typos, actionlint, yamllint, rumdl and Gitleaks.
See `.config/prek.yaml` for the file filters and hook stages.

### CI

GitHub Actions runs the jobs in `.github/workflows/checks.yml` on pull requests and pushes to `main`.
CI runs REUSE in a separate job and checks external links online.

### Other commands

- `just --list` lists top-level recipes and modules. Use `just --list --list-submodules` to include module recipes.
- `just doctor` prints the platform, project root and core tool versions.
- `just fmt-check` checks the justfile's formatting.
- `just pin` rewrites workflow files to pin actions to commit SHAs.
- `just clean` removes caches listed in its confirmation prompt.
- `just --list pm` lists the management recipes.
- `just pm ready` lists issues that are ready to start.
- `just pm close <id>` closes an issue and verifies its state.
- `just pm sync` exports issues to `.beads/issues.jsonl`.
- `just pm changes` lists SpecScore ideas.
- `just pm skills --harness claude` syncs skills for the installed SpecScore version into this checkout's `.claude/skills/`.
- `knope document-change` adds a change file in `.changeset/` for the next release notes.

### Add a recipe

Shared recipes live in `justfile`. Jilid recipes live in `.config/just/typst.just`.
Give each recipe a `[group]` and put a one-line summary immediately above its attributes.
Management recipes live in `.config/just/pm.just`.

### Add a tool or package

Add each tool to `nix/packages.nix` and pin it in `.config/mise.toml`. Never install tools globally.

### Update from the template

Run `just update` to pull template changes. It runs `copier update --answers-file .config/.copier.yml`; Copier reads the answers file name from the command line during an update. Review the diff and resolve conflicts with your project's edits to files from the template. Run `nix flake update nixpkgs` if `just lint` rejects a recipe that `just` can run.
If your previous template revision still declares setup tasks, review it first and pass `--trust` together with `--skip-tasks` for the one-time upgrade to a task-free revision.
If devenv installed your old hook, remove its generated pre-commit hook before running `just hooks` again.

### Management

- `bd` holds tasks and issues in `.beads`. Pass multiple IDs to `just pm close` to close them together. Set `github.repository` in Beads to sync the closed issues to GitHub. The recipe uses `gh` to verify linked issues.
- Run `just pm triage` after GitHub issues change. It pulls them into Beads and refreshes `.beads/issues.jsonl`.
- SpecScore holds change specs in `docs/spec/`. Use `docs/` as the project root and write a change before work that alters tools, recipes or checks.
- Before creating a Feature, set `project.org` and `project.repo` in `docs/specscore.yaml` to your GitHub owner and repository if Copier left them incomplete.
- Run `just pm validate` before opening a pull request that changes the specs.

#### After cloning

1. Run `just pm bootstrap` to rebuild your issue database from `.beads/issues.jsonl`.
2. Run `just pm skills --harness claude` to sync SpecScore skills into this checkout.

Run `just pm ready` to list ready issues.

#### Update from OpenSpec

After `copier update`, activate the updated toolchain.
Copier adds the SpecScore starter files and preserves your existing `openspec/` files.
Convert living requirements into SpecScore Features under `docs/spec/features/` and pending work into Ideas under `docs/spec/ideas/`.
Use `specscore feature new --project docs` and `specscore idea new <slug> --project docs` to create the new documents.

Run `just pm validate` to check the converted specs.
Once validation passes, commit or back up the originals before removing `openspec/` and its old generated skills and commands.
Run `just pm skills --harness claude` to install the new Claude skills in the checkout.

## Jilid commands

`just check` includes `just typst-check`, which checks presets, formatting, Bash scripts, Typst files, README options, example compilation, and visual tests.
Run `just package-check` to check a package from `HEAD` with Typst Universe tooling.
Start Docker first. This check downloads Typst dependencies and a pinned checker image.

```sh
just watch              # preview template/main.typ with this checkout
just fmt                # format all .typ files
just new-test name      # create tests/name/test.typ
just new-preset name    # create a university preset and its visual test
just presets            # update presets/mod.typ and README's bundled presets
just test-update name   # accept new reference images
just thumbnail          # regenerate thumbnail.png from template/main.typ
just example            # regenerate docs/example.pdf
just links ""           # check links online
```

Use `just watch` to preview changes. A plain `typst compile template/main.typ` uses a published Jilid version.

To sync skills outside this checkout, point SpecScore at your agent's skills directory.
CI skips skill installation.

```sh
specscore --no-telemetry skills sync --dir /path/to/skills --dry-run
specscore --no-telemetry skills sync --dir /path/to/skills
```

## Releasing (maintainer)

[Knope](https://knope.tech) prepares each release from commit titles and `.changeset/` files.

1. Every push to `main` updates one pull request titled `chore: release X.Y.Z`. It holds a new version in `typst.toml`, every matching import and `CHANGELOG.md`.
2. Merge that pull request to tag its version and publish a GitHub release.
3. A workflow then checks this package and pushes branch `jilid-X.Y.Z` to your fork of [typst/packages](https://github.com/typst/packages).
4. Open that workflow run and follow its summary link to submit a version to Typst Universe. Skipping a version is fine.

Use `feat` and `fix` only for changes that users of this package can see. Run `knope document-change` to add longer release notes.

To add commits to an open Typst Universe pull request, use a sparse checkout of your fork next to this repository. `just package` commits an update there and prints commands to push it.

```sh
git clone --depth 1 --no-checkout --filter="tree:0" https://github.com/<you>/packages ../typst-packages
git -C ../typst-packages sparse-checkout set packages/preview/jilid
git -C ../typst-packages remote add upstream https://github.com/typst/packages
git -C ../typst-packages checkout main
just package
```

Set `JILID_PACKAGES` to use another checkout.

## Licence

Your contribution falls under the licence of this repository.
