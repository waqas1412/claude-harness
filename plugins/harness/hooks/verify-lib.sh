#!/bin/sh
# verify-lib.sh repo|tree: run inside a git work tree.
#   repo: the main repository's directory name, the same for every worktree of it.
#   tree: a hash of the whole working tree (tracked, staged, unstaged and untracked-but-not-ignored),
#         computed in a throwaway index so the real index is never touched.
case "$1" in
  repo)
    common=$(git rev-parse --path-format=absolute --git-common-dir) || exit 1
    basename "$(dirname "$common")"
    ;;
  tree)
    tmp=$(mktemp) || exit 1
    idx=$(git rev-parse --git-path index)
    [ -f "$idx" ] && cp "$idx" "$tmp"
    GIT_INDEX_FILE=$tmp git add -A >/dev/null 2>&1
    GIT_INDEX_FILE=$tmp git write-tree
    rm -f "$tmp"
    ;;
  *) echo "usage: verify-lib.sh repo|tree" >&2; exit 2 ;;
esac
