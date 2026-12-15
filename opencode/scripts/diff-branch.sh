#!/usr/bin/env bash
# Based on Zed "view branch diff" feature

set -euo pipefail

refs="$(git for-each-ref --format=$'%(refname)\t%(symref)' \
  refs/remotes/upstream/HEAD \
  refs/remotes/origin/HEAD \
  refs/heads/ 2>/dev/null || true)"

remote_head_target() {
  printf '%s\n' "$refs" | awk -F '\t' -v name="$1" '$1 == name { print $2; exit }'
}

for remote in upstream origin; do
  target="$(remote_head_target "refs/remotes/${remote}/HEAD")"
  if [[ "$target" == refs/remotes/* ]]; then
    printf '%s\n' "${target#refs/remotes/}"
    exit 0
  fi
done

local_branch_exists() {
  printf '%s\n' "$refs" | awk -F '\t' -v name="refs/heads/$1" '$1 == name { found = 1; exit } END { exit !found }'
}

default_init="$(git config init.defaultBranch 2>/dev/null || true)"
if [[ -n "$default_init" ]] && local_branch_exists "$default_init"; then
  printf '%s\n' "$default_init"
  exit 0
fi

for branch in main master; do
  if local_branch_exists "$branch"; then
    printf '%s\n' "$branch"
    exit 0
  fi
done

printf 'Could not determine default branch\n' >&2
exit 1
