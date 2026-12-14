---
paths:
  - "**/*.sh"
  - "**/*.bash"
  - "**/.github/workflows/*.yml"
  - "**/.github/workflows/*.yaml"
  - "**/action.yml"
  - "**/action.yaml"
  - "**/Dockerfile*"
  - "**/docker-compose*.yml"
  - "**/compose*.yml"
  - "**/buildspec*.yml"
---
# Bash, GitHub Actions, Docker (GNU bash manual, docs.github.com and docs.docker.com, current docs)

- Do start bash scripts with `set -euo pipefail`. Pipefail is off by default, so the pipeline's
  status is otherwise the last command's status only.
- Trap: `set -e` ignores a failing command in an `if` test, a `while`/`until` condition, or the
  left side of `&&`/`||`. Check those statuses by hand.
- Trap: `set -e` ignores a failing stage of a pipeline except the last. Rely on pipefail or check
  each stage.
- Trap: with pipefail, `cmd | grep -q pat` can report failure even on a match. `grep -q` exits
  early and the writer can get SIGPIPE. Capture output first, or use `if grep -q pat <<<"$out"`.
- Trap: `set -e` applies to each subshell separately. Don't rely on it inside `$(...)` or `( ... )`.
  Check each command's status there.
- Do use `trap '...' EXIT` for temp-file and lock cleanup. The EXIT action runs when the shell exits.
- Trap: `trap ... ERR` fires for any failing pipeline, list, or compound command, including ones
  errexit ignores. Don't use it as the main error handler.
- Do pass untrusted `${{ github.event.* }}` values (PR title, body, branch names) through `env:`
  and read them as `"$VAR"` in `run:`. Never interpolate them into the script text.
- Do pin third-party actions to a full-length commit SHA. Tags and branches such as `@main` can be
  moved, and GitHub says to use a SHA for third-party actions.
- Do set a top-level `permissions:` block on every workflow, `permissions: {}` for none, and grant
  per job. Default `GITHUB_TOKEN` to read-only contents.
- Don't use `pull_request_target` to check out or run PR head code. It runs in the base-branch
  context with secrets and a write token, which enables cache poisoning and privilege escalation.
- Don't expect secrets in `pull_request` jobs from forks. Secrets are not passed and `GITHUB_TOKEN`
  is read-only, so design fork-triggered jobs to need no secrets.
- Do use OIDC (`permissions: id-token: write` plus a cloud role) for AWS instead of storing
  long-lived access keys as secrets.
- Do write outputs and env as `echo "name=value" >> "$GITHUB_OUTPUT"` and `>> "$GITHUB_ENV"`.
  Don't use `::set-output`, which is superseded. Multiline values need a `name<<DELIM` block.
- Do add `concurrency:` with a group key to PR workflows so one run per group executes at a time.
  Add `cancel-in-progress: true` only where cancelling a running job is safe.
- Do pin base images to a version tag plus digest (`image:tag@sha256:...`). Tags are mutable.
- Do copy only artifacts into the final stage with `COPY --from=<stage>` in a multi-stage build.
- Do use `COPY` for local files. Use `ADD` only to fetch a remote artifact.
- Do add a `USER` with a non-root uid in the final stage. Don't install or use `sudo`, which has
  unpredictable TTY and signal-forwarding behavior.
- Do add a `.dockerignore` so secrets, `.git`, and local build output stay out of the build context.
- Do combine `apt-get update` and `apt-get install` in one `RUN` line, so a cached update layer
  can't leave a stale package index behind.
- Do order layers so slow, rarely changing steps (dependency manifests, install) come before the
  source `COPY`. A changed early layer rebuilds every later layer.
- Do use exec form (`ENTRYPOINT ["x"]`, `CMD ["x"]`) so the process is PID 1 and gets SIGTERM.
  Trap: shell form runs under `/bin/sh -c`, which does not pass signals.
- Don't pass secrets through `ARG` or `ENV`. The build-secrets docs say they persist in the image.
  Mount them with `RUN --mount=type=secret,id=...` for one instruction instead.

Sources: https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html ;
https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html ;
https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions ;
https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax ;
https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows ;
https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-commands ;
https://docs.github.com/en/actions/writing-workflows/choosing-what-your-workflow-does/using-pre-written-building-blocks-in-your-workflow ;
https://docs.docker.com/build/building/best-practices/ ; https://docs.docker.com/build/building/secrets/ ;
https://docs.docker.com/reference/dockerfile/
