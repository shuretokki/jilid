#!/usr/bin/env bash
set -euo pipefail

version=$(just _version)
branch="jilid-$version"
read -r -a files <<< "$PACKAGE_FILES"
links=$(just _docs)
mapfile -t docs < <(if [ -n "$links" ]; then printf '%s\n' "$links"; fi)
files+=("${docs[@]}")
if [ -n "$(git status --porcelain -- "${files[@]}")" ]; then
  echo "error: commit these first, the package is built from HEAD:" >&2
  git status --short -- "${files[@]}" >&2
  exit 1
fi
just _validate

p=$(realpath -m "$PACKAGES")
if ! git -C "$p" rev-parse --git-dir >/dev/null 2>&1; then
  echo "error: no packages checkout at $p, see .github/CONTRIBUTING.md or set JILID_PACKAGES" >&2
  exit 1
fi
if [ "$(git -C "$p" config --bool core.sparseCheckout || true)" = true ]; then
  paths=$(git -C "$p" sparse-checkout list)
  if ! grep -qxE 'packages(/preview(/jilid)?)?' <<< "$paths"; then
    echo "error: $p does not check out packages/preview/jilid" >&2
    echo "fix: git -C $p sparse-checkout add packages/preview/jilid" >&2
    exit 1
  fi
fi
if [ -n "$(git -C "$p" status --porcelain)" ]; then
  echo "error: $p has uncommitted changes:" >&2
  git -C "$p" status --short >&2
  exit 1
fi

if git -C "$p" fetch -q --depth 1 upstream main 2>/dev/null; then
  base=upstream/main
else
  echo "warning: could not fetch upstream, using local main" >&2
  base=main
fi
if git -C "$p" cat-file -e "$base:packages/preview/jilid/$version" 2>/dev/null; then
  echo "error: jilid $version is already published, bump the version in typst.toml" >&2
  exit 1
fi
just typst-check

if git -C "$p" rev-parse --verify -q "refs/heads/$branch" >/dev/null; then
  git -C "$p" checkout -q "$branch"
else
  git -C "$p" checkout -q -b "$branch" "$base"
fi
dir="$p/packages/preview/jilid/$version"
rm -rf "$dir"
just _stage "$dir"
just _try-init "$dir"

git -C "$p" add -A "packages/preview/jilid/$version"
remote=$(git -C "$p" ls-remote origin "$branch" 2>/dev/null | cut -f1)
# amend only unpublished commits to preserve review comments.
pushed=false
if [ -n "$remote" ] && git -C "$p" merge-base --is-ancestor HEAD "$remote" 2>/dev/null; then
  pushed=true
fi
repo=$(git remote get-url origin | sed -E 's#.*github\.com[:/]##; s#\.git$##')
source="From $repo@$(git rev-parse HEAD)"
if git -C "$p" diff --cached --quiet; then
  echo "up to date: $branch already has this package"
elif git -C "$p" merge-base --is-ancestor HEAD "$base"; then
  git -C "$p" commit -q -m "jilid:$version" -m "$source"
  echo "committed jilid:$version on $branch"
elif [ "$pushed" = false ]; then
  git -C "$p" commit -q --amend -m "$(git -C "$p" log -1 --format=%s)" -m "$source"
  echo "amended $(git -C "$p" log -1 --format=%s) on $branch"
else
  prev=$(git -C "$p" log -1 --format=%b | sed -nE 's/.*@([0-9a-f]{40}).*/\1/p')
  changes=""
  if [ -n "$prev" ] && git merge-base --is-ancestor "$prev" HEAD 2>/dev/null; then
    changes=$(git log --reverse --format='- %s' "$prev..HEAD" -- "${files[@]}")
  fi
  if [[ "$changes" == '- '* && "$changes" != *$'\n'* ]]; then
    msg="jilid:$version: ${changes#- }"
  else
    msg="jilid:$version: update"
  fi
  git -C "$p" commit -q -m "$msg" -m "${changes:+$changes$'\n\n'}$source"
  echo "committed $msg on $branch"
fi

owner=$(git -C "$p" remote get-url origin | sed -E 's#.*github\.com[:/]([^/]+)/.*#\1#')
echo ""
echo "next, from $p:"
if [ -z "$remote" ]; then
  echo "  git push -u origin $branch"
  echo "  gh pr create -R typst/packages --base main --head $owner:$branch --title jilid:$version"
elif git -C "$p" merge-base --is-ancestor "$remote" HEAD 2>/dev/null; then
  echo "  git push origin $branch"
  echo "then reply on the pull request with what changed."
else
  echo "  git push --force-with-lease=$branch:$remote origin $branch"
fi
