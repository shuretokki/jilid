# Shared recipes for this project.
# Give each recipe a group, and put its summary on the last comment line.
set minimum-version := "1.56.0"
set default-list
set lazy
set export
set ignore-comments

[unix]
set shell := ["bash", "-euo", "pipefail", "-c"]

[windows]
set shell := ["pwsh.exe", "-NoLogo", "-NoProfile", "-Command"]

[group("pm")]
mod pm '.config/just/pm.just'

import '.config/just/typst.just'

root := justfile_directory()
system := os() + "/" + arch()
in_ci := env("CI", "false")

alias c := check
alias l := lint

# Run standard checks in parallel, with optional full checks.
[arg("mode", pattern="standard|full")]
[group("checks")]
[parallel]
check mode="standard": lint actions links typst-check
# Run text, YAML and recipe linters.
[group("checks")]
[parallel]
lint: typos yamllint just-lsp just-shellcheck nix-lint

[group("checks")]
typos *args:
    {{ require("typos") }} --config .config/text/typos.toml {{ args }}

# Lint every YAML file in strict mode.
[group("checks")]
yamllint *paths=".":
    {{ require("yamllint") }} --strict -c .config/text/yamllint.yaml {{ paths }}

# Analyze recipes for errors with just-lsp.
[group("checks")]
just-lsp:
    {{ require("just-lsp") }} analyze

# Check shell code in recipes with just-shellcheck.
[group("checks")]
just-shellcheck:
    {{ require("just-shellcheck") }}

# Check Nix formatting, style and unused code.
[group("checks")]
[unix]
nix-lint:
    find flake.nix nix -name "*.nix" -exec {{ require("nixfmt") }} --check {} +
    {{ require("statix") }} check .
    {{ require("deadnix") }} --fail flake.nix nix

# Explain where Nix checks run.
[group("checks")]
[windows]
nix-lint:
    @echo "Nix checks run in CI, WSL and Nix shells."

# Check workflows with actionlint, zizmor and pinact.
[group("checks")]
[parallel]
actions: actionlint zizmor pinact

[group("checks")]
actionlint:
    {{ require("actionlint") }}

# Audit workflows for insecure patterns.
[group("checks")]
zizmor:
    {{ require("zizmor") }} .github/workflows

# Verify that every action is pinned to a commit SHA.
[group("checks")]
pinact:
    {{ require("pinact") }} run --check

# Check links, offline by default.
[group("checks")]
links mode="--offline" *args:
    {{ require("lychee") }} {{ mode }} --no-progress --config .config/text/lychee.toml {{ args }} .

# Check licence headers.
[group("checks")]
[script("uv", "run", "--no-project", "--script")]
reuse:
    import shutil
    import subprocess

    reuse = shutil.which("reuse")
    command = [reuse] if reuse else ["uvx", "--from", "reuse[charset-normalizer]==6.2.0", "reuse"]
    raise SystemExit(subprocess.call([*command, "lint"]))

# Pin every action to a commit SHA. This rewrites workflow files.
[confirm("Rewrite the workflows to pin every action?")]
[group("fixes")]
pin:
    {{ require("pinact") }} run

# Pull template changes into this project. Extra flags go to copier, such as --trust.
[group("fixes")]
update *flags:
    {{ require("copier") }} update --answers-file .config/.copier.yml {{ flags }}

# Delete caches and build folders.
[confirm("Delete .direnv?")]
[group("fixes")]
[script("uv", "run", "--no-project", "--script")]
clean:
    import shutil
    from pathlib import Path

    for path in map(Path, [".direnv"]):
        if path.is_dir() and not path.is_symlink():
            shutil.rmtree(path)
        else:
            path.unlink(missing_ok=True)

# Install Git hooks that run prek.
[group("fixes")]
[script("uv", "run", "--no-project", "--script")]
hooks:
    import subprocess
    from pathlib import Path

    stages = ["pre-commit"]
    marker = b"written by just hooks"
    hooks = {}
    for stage in stages:
        hook = Path(subprocess.check_output(
            ["git", "rev-parse", "--git-path", f"hooks/{stage}"], encoding="utf-8",
        ).rstrip("\n"))
        if hook.is_symlink() or (hook.exists() and marker not in hook.read_bytes()):
            raise SystemExit(f"{hook} exists and was not written by just hooks.")
        hooks[hook] = stage
    for hook, stage in hooks.items():
        command = "prek run --config .config/prek.yaml --stage pre-commit"
        if stage != "pre-commit":
            command = f'prek hook-impl --config .config/prek.yaml --hook-type {stage} -- "$@"'
        shim = (
            "if command -v mise >/dev/null 2>&1; then\n"
            f"    exec mise exec -- {command}\n"
            "fi\n"
            f"exec {command}\n"
        )
        hook.parent.mkdir(parents=True, exist_ok=True)
        hook.write_bytes(b"#!/bin/sh\n# " + marker + b"\n" + shim.encode())
        hook.chmod(hook.stat().st_mode | 0o111)

# Print platform, project root and tool versions.
[group("info")]
[no-cd]
doctor:
    @echo "system: {{ system }}"
    @echo "root:   {{ root }}"
    @echo "ci:     {{ in_ci }}"
    {{ require("typos") }} --version
    {{ require("yamllint") }} --version
    {{ require("just-lsp") }} --version
    {{ require("just-shellcheck") }} --version
    {{ require("shellcheck") }} --version
    {{ require("actionlint") }} --version
    {{ require("zizmor") }} --version
    {{ require("pinact") }} --version
    {{ require("lychee") }} --version

export JUST_DRIFT_PATH := env("PATH")

# Patch mismatches only warn, because nixpkgs trails each release by days.
# Compare each installed tool with its pin in .config/mise.toml.
[group("info")]
[script("uv", "run", "--no-project", "--python", ">=3.11", "--script")]
drift:
    import os
    import re
    import shutil
    import subprocess
    import tomllib
    from pathlib import Path

    config = Path(".config/mise.toml")
    tools = tomllib.loads(config.read_text(encoding="utf-8"))["tools"]
    path = os.environ["JUST_DRIFT_PATH"]
    environment = {**os.environ, "PATH": path}
    executable_names = {"beads": "bd", "PowerShell": "pwsh"}
    failed = False
    for key, tool in tools.items():
        package = re.split(r"[/:]", key)[-1]
        options = {"version": tool} if isinstance(tool, str) else tool
        pin = options["version"]
        name = options.get("bin", executable_names.get(package, package))
        executable = shutil.which(name, path=path)
        if executable is None:
            print(f"missing: {name} (pin {pin})")
            failed = True
            continue
        result = subprocess.run(
            [executable, "--version"], env=environment,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace",
        )
        version = re.search(r"\d+\.\d+\.\d+", result.stdout)
        if result.returncode or not version:
            print(f"unknown version: {name} (pin {pin})")
            failed = True
            continue
        installed = version[0]
        if installed.rsplit(".", 1)[0] != pin.rsplit(".", 1)[0]:
            print(f"drift: {name} is {installed}, {config.as_posix()} pins {pin}")
            failed = True
        elif installed != pin:
            print(f"warn: {name} is {installed}, {config.as_posix()} pins {pin}")
    raise SystemExit(failed)

[group("info")]
fmt-check:
    just --unstable --fmt --check
