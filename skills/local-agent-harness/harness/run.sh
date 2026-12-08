#!/usr/bin/env bash
# Local agent harness: run each task in a fresh agent session, verify, then commit or revert.
#
# Usage: run.sh <harness.conf>
#
# The config is a shell file (see templates/harness.conf.example). Modes:
#   tickets  independent tasks. A failed task is reverted and the next one still runs.
#   chain    phases of one feature sharing HANDOFF_FILE. A phase passes only if the
#            verify command succeeds AND the handoff file was rewritten. The first
#            failure stops the chain and leaves the working tree as is for inspection.
# MAX_ATTEMPTS > 1 retries a failed task in a fresh session, feeding back the verify output.
# If the verify output has a line "score: <number>" (lower is better, e.g. visual-diff.py),
# each retry starts from the best attempt so far, and a failed task keeps the best one.
# Resume: rerunning the same config skips tasks that already have a verified commit.
# OUT_DIR/state.json tells an outside viewer what is going on: status (running, done,
# stopped, interrupted), harness pid, task list, current task and attempt.
set -u

die() { echo "harness: $*" >&2; exit 2; }

[ $# -eq 1 ] || die "usage: run.sh <harness.conf>"
[ -f "$1" ] || die "config not found: $1"
CONF=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
HERE=$(cd "$(dirname "$0")" && pwd)

# Defaults, overridable by the config.
MODE=tickets
TIMEOUT_MIN=45
HANDOFF_FILE=""
PROMPT_TEMPLATE=""
COMMIT_PREFIX="agent"
MAX_ATTEMPTS=1
VERIFY_BASELINE=yes
FEEDBACK_LINES=60
# Export every config variable so adapters (child processes) can read AGENT_* settings.
set -a
# shellcheck source=/dev/null
. "$CONF"
set +a

for v in APP_DIR TASKS_DIR OUT_DIR VERIFY_CMD ADAPTER; do
  [ -n "${!v:-}" ] || die "missing $v in $CONF"
done
[ "$MODE" = tickets ] || [ "$MODE" = chain ] || die "MODE must be tickets or chain"
[ "$MODE" = tickets ] || [ -n "$HANDOFF_FILE" ] || die "chain mode needs HANDOFF_FILE"
[ -x "$ADAPTER" ] || die "adapter not executable: $ADAPTER"
git -C "$APP_DIR" rev-parse --git-dir > /dev/null 2>&1 || die "APP_DIR is not a git repo: $APP_DIR"
[ -z "$(git -C "$APP_DIR" status --porcelain)" ] \
  || die "APP_DIR has uncommitted changes (a task interrupted by a crash or a stop?). Inspect them, then commit them, or drop them with: git -C \"$APP_DIR\" reset --hard && git -C \"$APP_DIR\" clean -fd"

[ -n "$PROMPT_TEMPLATE" ] || PROMPT_TEMPLATE="$HERE/../templates/prompt-$MODE.md"
[ -f "$PROMPT_TEMPLATE" ] || die "prompt template not found: $PROMPT_TEMPLATE"

TIMEOUT_BIN=$(command -v timeout || command -v gtimeout || true)
[ -n "$TIMEOUT_BIN" ] || echo "harness: no timeout/gtimeout found, tasks run without time limit" >&2

mkdir -p "$OUT_DIR"
# The starting state must pass verification, otherwise every task would be blamed for
# a failure that was already there (e.g. a file the .gitignore keeps out of the repo).
if [ "$VERIFY_BASELINE" != no ]; then
  if ! (cd "$APP_DIR" && eval "$VERIFY_CMD") > "$OUT_DIR/baseline.verify.txt" 2>&1; then
    die "VERIFY_CMD fails before any task (see $OUT_DIR/baseline.verify.txt). Fix the project first, or set VERIFY_BASELINE=no if it is expected to fail until the first task is done (e.g. mockup work)."
  fi
fi
RESULTS="$OUT_DIR/results.tsv"
[ -f "$RESULTS" ] || printf 'task\tstatus\tminutes\tagent_exit\tnote\tattempts\n' > "$RESULTS"

# A task is done when its verified commit exists: the git history is the source of truth.
is_done() { git -C "$APP_DIR" log --format=%s | grep -Fxq "$COMMIT_PREFIX: $1 (verified)"; }
any_done=0
for task in "$TASKS_DIR"/*.md; do
  [ -f "$task" ] && is_done "$(basename "$task" .md)" && any_done=1
done
# A fresh chain starts without a handoff; a resumed one keeps the last phase's handoff.
[ "$MODE" = chain ] && [ $any_done -eq 0 ] && rm -f "$HANDOFF_FILE"
export HANDOFF_FILE APP_DIR

# Save the current changes of the task as a diff, and restore them later.
snapshot() { # snapshot <diff-file>
  git -C "$APP_DIR" add -A
  git -C "$APP_DIR" diff --cached --binary > "$1"
  git -C "$APP_DIR" reset -q
}
restore() { # restore <diff-file>
  git -C "$APP_DIR" reset -q --hard
  git -C "$APP_DIR" clean -qfd
  [ -s "$1" ] && git -C "$APP_DIR" apply --binary "$1"
}
# Last "score: <number>" line of a verify output, empty if none.
score_of() { grep -E '^score: [0-9]+(\.[0-9]+)?$' "$1" | tail -1 | cut -d' ' -f2; }
lower() { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a < b) }'; }

# State file for outside viewers (dashboards). Written atomically.
json_str() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }
now_iso() { date -u +%Y-%m-%dT%H:%M:%SZ; }
RUN_STARTED=$(now_iso)
TASK_LIST=""
for task in "$TASKS_DIR"/*.md; do
  [ -f "$task" ] && TASK_LIST="${TASK_LIST:+$TASK_LIST, }$(json_str "$(basename "$task" .md)")"
done
write_state() { # write_state <status> [<task> <attempt> <task-started>]
  local current=null
  [ $# -ge 4 ] && current="{\"task\": $(json_str "$2"), \"attempt\": $3, \"startedAt\": \"$4\"}"
  printf '{"status": "%s", "pid": %s, "startedAt": "%s", "updatedAt": "%s", "tasks": [%s], "current": %s}\n' \
    "$1" "$$" "$RUN_STARTED" "$(now_iso)" "$TASK_LIST" "$current" > "$OUT_DIR/state.json.tmp"
  mv "$OUT_DIR/state.json.tmp" "$OUT_DIR/state.json"
}
on_stop() {
  [ -n "$AGENT_PID" ] && kill_tree "$AGENT_PID"
  write_state interrupted
  echo "harness: stopped, the current task's changes are left in the working tree" >&2
  exit 130
}
trap on_stop INT TERM

file_hash() { [ -f "$1" ] && cksum < "$1" || echo none; }

# Render the prompt: replace placeholders with the task text and paths.
render_prompt() { # render_prompt <task-file> <out-file>
  TASK_FILE="$1" TASK_TEXT="$(cat "$1")" APP_DIR="$APP_DIR" HANDOFF_FILE="$HANDOFF_FILE" \
    awk '{
      gsub(/\{TASK_FILE\}/, ENVIRON["TASK_FILE"]);
      gsub(/\{APP_DIR\}/, ENVIRON["APP_DIR"]);
      gsub(/\{HANDOFF_FILE\}/, ENVIRON["HANDOFF_FILE"]);
      if ($0 ~ /\{TASK_TEXT\}/) { print ENVIRON["TASK_TEXT"]; next }
      print
    }' "$PROMPT_TEMPLATE" > "$2"
}

# Run the agent once. Sets agent_exit. The agent runs in the background so that a stop
# signal reaches the harness at once (bash defers traps until a foreground child exits).
AGENT_PID=""
run_agent() { # run_agent <prompt> <log>
  if [ -n "$TIMEOUT_BIN" ]; then
    "$TIMEOUT_BIN" "$((TIMEOUT_MIN * 60))" "$ADAPTER" "$1" "$APP_DIR" "$2" < /dev/null &
  else
    "$ADAPTER" "$1" "$APP_DIR" "$2" < /dev/null &
  fi
  AGENT_PID=$!
  wait "$AGENT_PID"
  agent_exit=$?
  AGENT_PID=""
}

# Kill a process and all its descendants (timeout -> adapter -> agent CLI).
kill_tree() { # kill_tree <pid>
  local child
  for child in $(pgrep -P "$1" 2>/dev/null); do kill_tree "$child"; done
  kill -TERM "$1" 2>/dev/null
}

# Verify the current state. Sets ok and note.
verify() { # verify <id> <handoff-hash-before>
  ok=1
  [ "$agent_exit" -eq 124 ] && note="timeout"
  (cd "$APP_DIR" && eval "$VERIFY_CMD") > "$OUT_DIR/$1.verify.txt" 2>&1 || { ok=0; note="${note:+$note, }verify failed"; }
  # Ticket-specific checks: each "Check: <command>" line of the task file must pass too,
  # so a deliverable the shared VERIFY_CMD cannot see (a report, a doc) is enforced.
  local cmd check_failed=0
  while IFS= read -r cmd; do
    if ! (cd "$APP_DIR" && eval "$cmd") < /dev/null >> "$OUT_DIR/$1.verify.txt" 2>&1; then
      echo "CHECK FAILED: $cmd" >> "$OUT_DIR/$1.verify.txt"
      check_failed=1
    fi
  done < <(sed -n 's/^Check: //p' "$task")
  [ $check_failed -eq 1 ] && { ok=0; note="${note:+$note, }check failed"; }
  if [ "$MODE" = chain ] && [ "$(file_hash "$HANDOFF_FILE")" = "$2" ]; then
    ok=0; note="${note:+$note, }handoff not rewritten"
  fi
  if [ -z "$(git -C "$APP_DIR" status --porcelain)" ]; then
    ok=0; note="${note:+$note, }no change"
  fi
}

write_state running
stopped=0
for task in "$TASKS_DIR"/*.md; do
  [ -f "$task" ] || die "no .md task in $TASKS_DIR"
  id=$(basename "$task" .md)
  if is_done "$id"; then
    # Same results file (a resume): the task already has its line, do not add a second.
    if ! cut -f1 "$RESULTS" | grep -qxF "$id"; then
      printf '%s\tSKIP\t0\t-\talready verified in an earlier run\t0\n' "$id" >> "$RESULTS"
    fi
    continue
  fi
  handoff_before=$(file_hash "$HANDOFF_FILE")
  start=$(date +%s)
  task_started=$(now_iso)

  attempt=1 best_attempt=0 best_score="" note=""
  while :; do
    if [ "$attempt" -eq 1 ]; then
      prompt="$OUT_DIR/$id.prompt.md"; log="$OUT_DIR/$id.log"
      render_prompt "$task" "$prompt"
    else
      # Retry in a fresh session, on top of the previous (or best) attempt's changes,
      # with its verification output fed back.
      prev=$((attempt - 1)) from=$((attempt - 1))
      [ "$best_attempt" -gt 0 ] && from=$best_attempt
      prompt="$OUT_DIR/$id.attempt$attempt.prompt.md"; log="$OUT_DIR/$id.attempt$attempt.log"
      render_prompt "$task" "$prompt"
      {
        echo
        echo "PREVIOUS ATTEMPT $prev FAILED VERIFICATION ($note)."
        if [ "$from" -ne "$prev" ]; then
          echo "It scored worse than attempt $from, so the working tree was reset to attempt $from"
          echo "(best so far, score $best_score). Improve on it, do not start over."
        else
          echo "The working tree already contains that attempt's changes: fix them, do not start over."
        fi
        echo "Last $FEEDBACK_LINES lines of the verification output of attempt $from:"
        echo '```'
        tail -n "$FEEDBACK_LINES" "$OUT_DIR/$id.attempt$from.verify.txt"
        echo '```'
      } >> "$prompt"
    fi
    note=""
    write_state running "$id" "$attempt" "$task_started"
    run_agent "$prompt" "$log"
    verify "$id" "$handoff_before"
    cp "$OUT_DIR/$id.verify.txt" "$OUT_DIR/$id.attempt$attempt.verify.txt"
    [ $ok -eq 1 ] && break
    score=$(score_of "$OUT_DIR/$id.verify.txt")
    if [ -n "$score" ]; then
      snapshot "$OUT_DIR/$id.attempt$attempt.diff"
      if [ -z "$best_score" ] || lower "$score" "$best_score"; then
        best_score=$score best_attempt=$attempt
      fi
    fi
    [ "$attempt" -ge "$MAX_ATTEMPTS" ] && break
    [ "$best_attempt" -gt 0 ] && [ "$best_attempt" -ne "$attempt" ] && restore "$OUT_DIR/$id.attempt$best_attempt.diff"
    attempt=$((attempt + 1))
  done
  if [ $ok -ne 1 ] && [ "$best_attempt" -gt 0 ]; then
    [ "$best_attempt" -ne "$attempt" ] && restore "$OUT_DIR/$id.attempt$best_attempt.diff"
    note="$note, best attempt $best_attempt (score $best_score)"
  fi
  minutes=$(( ($(date +%s) - start) / 60 ))

  if [ $ok -eq 1 ]; then
    [ "$MODE" = chain ] && cp "$HANDOFF_FILE" "$OUT_DIR/HANDOFF-after-$id.md"
    git -C "$APP_DIR" add -A
    git -C "$APP_DIR" commit -qm "$COMMIT_PREFIX: $id (verified)"
    printf '%s\tPASS\t%s\t%s\t%s\t%s\n' "$id" "$minutes" "$agent_exit" "$note" "$attempt" >> "$RESULTS"
  else
    git -C "$APP_DIR" add -A
    git -C "$APP_DIR" diff --cached > "$OUT_DIR/$id.failed.diff"
    git -C "$APP_DIR" reset -q
    printf '%s\tFAIL\t%s\t%s\t%s\t%s\n' "$id" "$minutes" "$agent_exit" "$note" "$attempt" >> "$RESULTS"
    if [ "$MODE" = chain ]; then
      echo "harness: $id failed ($note), chain stopped, working tree left for inspection" >&2
      stopped=1
      break
    fi
    git -C "$APP_DIR" reset -q --hard
    git -C "$APP_DIR" clean -qfd
  fi
done

[ $stopped -eq 1 ] && write_state stopped || write_state done
column -t -s "$(printf '\t')" "$RESULTS" 2>/dev/null || cat "$RESULTS"
