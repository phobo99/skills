#!/usr/bin/env bash
# Print a GitHub "compare" URL that opens a pre-filled pull request form.
# It never creates the PR.
#
# Usage: pr-link.sh --title "<title>" [--base <branch>] [--head <branch>] [--body-file <path>]
set -euo pipefail

title="" base="" head="" body_file=""
while [ $# -gt 0 ]; do
  case "$1" in
    --title) title="$2"; shift 2 ;;
    --base) base="$2"; shift 2 ;;
    --head) head="$2"; shift 2 ;;
    --body-file) body_file="$2"; shift 2 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "pr-link: unknown argument: $1" >&2; exit 2 ;;
  esac
done

remote_url="$(git remote get-url origin 2>/dev/null)" || {
  echo "pr-link: no 'origin' remote in this repository" >&2; exit 1; }

# git@github.com:owner/repo.git | ssh://git@github.com/owner/repo | https://github.com/owner/repo.git
slug="$(printf '%s' "$remote_url" | sed -E 's#^(git@|ssh://git@|https?://)([^/:]+)[:/]##; s#\.git$##; s#/$##')"
host="$(printf '%s' "$remote_url" | sed -E 's#^(git@|ssh://git@|https?://)([^/:]+).*#\2#')"
case "$host" in
  *github.com) ;;
  *) echo "pr-link: origin is not on github.com ($host); this script only supports GitHub" >&2; exit 1 ;;
esac

[ -n "$head" ] || head="$(git branch --show-current)"
[ -n "$head" ] || { echo "pr-link: detached HEAD; pass --head" >&2; exit 1; }

if [ -z "$base" ]; then
  base="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##' || true)"
fi
if [ -z "$base" ]; then
  for b in main master; do
    if git show-ref --verify --quiet "refs/heads/$b" || git show-ref --verify --quiet "refs/remotes/origin/$b"; then
      base="$b"; break
    fi
  done
fi
[ -n "$base" ] || { echo "pr-link: cannot detect the base branch; pass --base" >&2; exit 1; }

if [ "$head" = "$base" ]; then
  echo "pr-link: head and base are both '$head'; create a feature branch first" >&2; exit 1
fi

urlencode() { python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.stdin.read(), safe=""))'; }

url="https://github.com/$slug/compare/$base...$head?expand=1"
[ -z "$title" ] || url="$url&title=$(printf '%s' "$title" | urlencode)"

if [ -n "$body_file" ]; then
  with_body="$url&body=$(urlencode < "$body_file")"
  if [ "${#with_body}" -le 6000 ]; then
    url="$with_body"
  else
    echo "pr-link: description too long for the URL; paste it manually" >&2
  fi
fi

printf '%s\n' "$url"
