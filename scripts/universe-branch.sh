#!/usr/bin/env bash
set -euo pipefail

version=$(just _version)
branch="jilid-$version"
fork_url=${FORK_URL:-https://github.com/$FORK_OWNER/packages}
fork=$(mktemp -d)
trap 'rm -rf "$fork"' EXIT

auth=$(printf 'x-access-token:%s' "$FORK_TOKEN" | base64 -w0)
echo "::add-mask::$auth"
export GIT_CONFIG_COUNT=3
export GIT_CONFIG_KEY_0="http.$fork_url.extraheader" GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $auth"
export GIT_CONFIG_KEY_1=user.name GIT_CONFIG_VALUE_1="github-actions[bot]"
export GIT_CONFIG_KEY_2=user.email GIT_CONFIG_VALUE_2="41898282+github-actions[bot]@users.noreply.github.com"

# branch from this fork's main. An app token cannot push newer upstream commits that change workflows.
git clone -q --depth 1 --no-checkout --filter=tree:0 --branch main "$fork_url" "$fork"
git -C "$fork" sparse-checkout set packages/preview/jilid
git -C "$fork" checkout -q main
JILID_PACKAGES="$fork" just package
git -C "$fork" push -q origin "$branch"

title=$(jq -rn --arg text "jilid:$version" '$text | @uri')
body=$(jq -rn --arg text "Update jilid to $version. Changes: https://github.com/$FORK_OWNER/jilid/releases/tag/v$version" '$text | @uri')
link="https://github.com/typst/packages/compare/main...$FORK_OWNER:packages:$branch?expand=1&title=$title&body=$body"
printf '%s\n' \
  "## Typst Universe" "" \
  "Branch \`$branch\` is ready. [Open its pull request]($link) to publish jilid $version, or skip this version." \
  >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"
