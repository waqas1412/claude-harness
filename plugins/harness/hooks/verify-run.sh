#!/bin/sh
# verify-run.sh [dir]: run the repo's verify commands and, when every one passes, stamp the working
# tree so block-unverified-git.sh lets a commit, push or PR through. Commands come from
# $CLAUDE_VERIFY_COMMANDS (default ~/.claude/hooks/verify-commands.tsv): `repo<TAB>command` lines, run
# in file order from the repo top. A repo with no lines has nothing to run and is not gated.
cd "${1:-.}" || exit 1
top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "verify-run: not a git repo" >&2; exit 1; }
cd "$top" || exit 1
dir=$(dirname "$0")
repo=$(sh "$dir/verify-lib.sh" repo)
cmds=$(awk -F'\t' -v r="$repo" '$1 == r { print $2 }' "${CLAUDE_VERIFY_COMMANDS:-$HOME/.claude/hooks/verify-commands.tsv}" 2>/dev/null)
[ -n "$cmds" ] || { echo "verify-run: no commands listed for $repo"; exit 0; }

printf '%s\n' "$cmds" | while IFS= read -r c; do
  echo "verify-run[$repo]: $c"
  sh -c "$c" || { echo "verify-run[$repo]: FAILED: $c" >&2; exit 1; }
done || exit 1

sh "$dir/verify-lib.sh" tree > "$(git rev-parse --git-path claude-verified)"
echo "verify-run[$repo]: all passed, tree stamped"
