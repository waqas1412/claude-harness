#!/bin/sh
# PreToolUse / Bash: block `git commit`, `git push` and `gh pr create` in a repo whose working tree
# does not match the tree verify-run.sh last stamped after lint, build and tests all passed.
# Repos with no lines in verify-commands.tsv are not gated, so a missing file degrades to a no-op.
# Same segment rules as block-force-push.sh: judge each shell segment alone, and only when it BEGINS
# with the command, so prose inside a commit message never matches.
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
dir=$(dirname "$0")
list=${CLAUDE_VERIFY_COMMANDS:-$HOME/.claude/hooks/verify-commands.tsv}
[ -f "$list" ] || exit 0

GIT_START='^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*git[[:space:]]+(-[cC][[:space:]]+[^[:space:]]+[[:space:]]+|--[a-z-]+(=[^[:space:]]*)?[[:space:]]+)*(commit|push)([[:space:]]|$)'
GH_START='^[[:space:]]*gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)'
CD_START='^[[:space:]]*cd[[:space:]]+'

here=${cwd:-$PWD}
printf '%s\n' "$cmd" | tr ';&|' '\n\n\n' | while IFS= read -r seg; do
  if printf '%s' "$seg" | LC_ALL=C grep -qE "$CD_START"; then
    to=$(printf '%s' "$seg" | sed -E 's/^[[:space:]]*cd[[:space:]]+//; s/[[:space:]]+$//; s/^"(.*)"$/\1/')
    case "$to" in "~"*) to="$HOME${to#\~}" ;; /*) ;; *) to="$here/$to" ;; esac
    here=$to
    continue
  fi
  printf '%s' "$seg" | LC_ALL=C grep -qE "$GIT_START|$GH_START" || continue
  at=$(printf '%s' "$seg" | sed -nE 's/.*git[[:space:]]+-C[[:space:]]+([^[:space:]]+).*/\1/p' | sed 's/^"//; s/"$//')
  case "$at" in "") at=$here ;; "~"*) at="$HOME${at#\~}" ;; /*) ;; *) at="$here/$at" ;; esac
  ( cd "$at" 2>/dev/null && git rev-parse --is-inside-work-tree >/dev/null 2>&1 ) || continue
  repo=$(cd "$at" && sh "$dir/verify-lib.sh" repo)
  awk -F'\t' -v r="$repo" '$1 == r { f = 1 } END { exit !f }' "$list" || continue
  stamp=$(cd "$at" && cat "$(git rev-parse --git-path claude-verified)" 2>/dev/null)
  now=$(cd "$at" && sh "$dir/verify-lib.sh" tree)
  if [ -z "$stamp" ] || [ "$stamp" != "$now" ]; then
    echo "Blocked: $repo has changes that have not passed lint, build and tests." >&2
    echo "  Run: sh ~/.claude/hooks/verify-run.sh \"$at\"  (in the background if it can pass 4 minutes), then retry." >&2
    printf '  segment: %s\n' "$(printf '%s' "$seg" | cut -c1-160)" >&2
    exit 2
  fi
done
