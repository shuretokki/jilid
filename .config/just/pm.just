[windows]
set shell := ["pwsh.exe", "-NoLogo", "-NoProfile", "-Command"]

# Create management folders in a fresh project.
[group("pm")]
[working-directory(justfile_directory())]
init:
    bd init --skip-agents --skip-hooks
    bd config set export.auto true
    {{ if path_exists(join(justfile_directory(), "docs/specscore.yaml")) == "true" { "specscore spec lint --project docs --no-telemetry" } else { "specscore init --project docs --no-telemetry" } }}

# Rebuild the issue database from .beads/issues.jsonl after a clone.
[group("pm")]
[working-directory(justfile_directory())]
bootstrap:
    bd bootstrap --yes

# List issues that are ready to start.
[group("pm")]
[working-directory(justfile_directory())]
ready:
    bd ready

# Close issues and verify their state in Beads and GitHub.
[group("pm")]
[positional-arguments]
[script("uv", "run", "--no-project", "--script")]
[working-directory(justfile_directory())]
close *ids:
    import json
    import os
    import re
    import subprocess
    import sys

    def read_json(*command):
        return json.loads(subprocess.check_output(command, encoding="utf-8"))

    ids = sys.argv[1:]
    if not ids:
        raise SystemExit("Pass at least one Beads issue ID to close.")

    failed = False
    try:
        repo = read_json("bd", "config", "get", "github.repository", "--json")["value"] or os.environ.get("GITHUB_REPOSITORY", "")
        if repo and not os.environ.get("GITHUB_TOKEN"):
            os.environ["GITHUB_TOKEN"] = subprocess.check_output(["gh", "auth", "token"], encoding="utf-8").strip()
        subprocess.run(["bd", "close", "--force", "--reason", "Completed", "--", *ids], check=True)
        if repo:
            subprocess.run(["bd", "github", "sync", "--prefer-local", "--issues", ",".join(ids)], check=True)

        for issue_id in ids:
            issue, = read_json("bd", "show", "--json", "--", issue_id)
            if issue["status"] != "closed":
                print(f"{issue_id}: Beads reports {issue['status']}.", file=sys.stderr)
                failed = True

            ref = issue.get("external_ref") or ""
            if re.fullmatch(r"https://github\.com/[^/]+/[^/]+/issues/[0-9]+/?", ref):
                target = [ref]
            elif re.fullmatch(r"github:[0-9]+", ref):
                if not repo:
                    print(f"{issue_id}: Set github.repository to verify {ref}.", file=sys.stderr)
                    failed = True
                    continue
                target = [ref.removeprefix("github:"), "--repo", repo]
            else:
                continue

            state = read_json("gh", "issue", "view", *target, "--json", "state")["state"]
            if state != "CLOSED":
                print(f"{issue_id}: GitHub reports {state} for {ref}.", file=sys.stderr)
                failed = True
    except subprocess.CalledProcessError as error:
        raise SystemExit(error.returncode) from error

    raise SystemExit(failed)

# Sync SpecScore skills to the project's Claude skills directory.
[arg("harness", long, pattern="claude")]
[group("pm")]
[working-directory(justfile_directory())]
skills harness="claude":
    specscore skills sync --no-telemetry --dir .{{ harness }}/skills

# Export issues to the JSONL file.
[group("pm")]
[working-directory(justfile_directory())]
sync:
    bd export -o .beads/issues.jsonl

# Pull GitHub issues into Beads, keeping local state, and export the JSONL file.
[group("pm")]
[script("uv", "run", "--no-project", "--script")]
[working-directory(justfile_directory())]
triage:
    import json
    import os
    import subprocess

    def read_text(*command):
        return subprocess.check_output(command, encoding="utf-8").strip()

    repo = json.loads(read_text("bd", "config", "get", "github.repository", "--json"))["value"]
    if not repo:
        repo = read_text("gh", "repo", "view", "--json", "nameWithOwner", "--jq", ".nameWithOwner")
        subprocess.run(["bd", "config", "set", "github.repository", repo], check=True)
    if not os.environ.get("GITHUB_TOKEN"):
        os.environ["GITHUB_TOKEN"] = read_text("gh", "auth", "token")
    subprocess.run(["bd", "github", "sync", "--pull-only", "--prefer-local"], check=True)
    subprocess.run(["bd", "export", "-o", ".beads/issues.jsonl"], check=True)

# Validate the specification tree.
[group("pm")]
[working-directory(justfile_directory())]
validate:
    specscore spec lint --project docs --severity warning --no-telemetry

# List open changes.
[group("pm")]
[working-directory(justfile_directory())]
changes:
    specscore idea list --project docs --no-telemetry
