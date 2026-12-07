#!/usr/bin/env bash
# Tests for harness/run.sh, using a fake agent. No dependency besides bash and git.
# Usage: bash tests/run_test.sh
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
RUN="$HERE/../harness/run.sh"
FAKE="$HERE/fake-adapter.sh"
failures=0

check() { # check <description> <command...>
  local desc=$1; shift
  if "$@"; then echo "ok   - $desc"; else echo "FAIL - $desc"; failures=$((failures + 1)); fi
}

# Build a sandbox: an app git repo, a tasks dir, a config file. Prints the sandbox path.
sandbox() { # sandbox <mode> <marker per task...>
  local mode=$1; shift
  local sb; sb=$(mktemp -d)
  mkdir -p "$sb/app" "$sb/tasks"
  (cd "$sb/app" && git init -q && git config user.name t && git config user.email t@t \
    && echo base > ok.txt && git add -A && git commit -qm base)
  local i=1
  for marker in "$@"; do
    printf 'TASK-ID:T%s\nDo something. FAKE:%s\n' "$i" "$marker" > "$sb/tasks/T$i.md"
    i=$((i + 1))
  done
  cat > "$sb/harness.conf" <<EOF
APP_DIR="$sb/app"
TASKS_DIR="$sb/tasks"
OUT_DIR="$sb/out"
MODE="$mode"
HANDOFF_FILE="$sb/HANDOFF.md"
VERIFY_CMD='test -f ok.txt && ! test -f bad.txt'
ADAPTER="$FAKE"
TIMEOUT_MIN=1
EOF
  echo "$sb"
}

commits() { git -C "$1/app" rev-list --count HEAD; }

# 1. tickets mode, all pass: one commit per task
sb=$(sandbox tickets pass pass)
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "tickets/pass: one commit per task" test "$(commits "$sb")" = 3
check "tickets/pass: results list 2 PASS" test "$(grep -c '	PASS	' "$sb/out/results.tsv")" = 2

# 2. tickets mode, failing task is reverted and the next task still runs
sb=$(sandbox tickets fail pass)
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "tickets/fail: failed task reverted (no bad.txt)" test ! -f "$sb/app/bad.txt"
check "tickets/fail: diff of failed task saved" test -s "$sb/out/T1.failed.diff"
check "tickets/fail: next task still committed" test "$(commits "$sb")" = 2
check "tickets/fail: results show FAIL then PASS" \
  test "$(tail -n +2 "$sb/out/results.tsv" | cut -f2 | tr '\n' ' ')" = "FAIL PASS "

# 3. chain mode: a phase that does not rewrite the handoff fails and stops the chain
sb=$(sandbox chain pass nohandoff pass)
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "chain/nohandoff: phase 2 marked FAIL" grep -q '^T2	FAIL' "$sb/out/results.tsv"
check "chain/nohandoff: phase 3 never ran" test ! -e "$sb/out/T3.log"
check "chain/nohandoff: only phase 1 committed" test "$(commits "$sb")" = 2

# 4. chain mode, all pass: handoff snapshot kept after each phase
sb=$(sandbox chain pass pass)
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "chain/pass: snapshot after phase 1" grep -q 'after T1' "$sb/out/HANDOFF-after-T1.md"
check "chain/pass: snapshot after phase 2" grep -q 'after T2' "$sb/out/HANDOFF-after-T2.md"
check "chain/pass: two phase commits" test "$(commits "$sb")" = 3

# 5. retries: a failed attempt is retried with the verify output fed back
sb=$(sandbox tickets retry)
echo 'MAX_ATTEMPTS=2' >> "$sb/harness.conf"
echo "VERIFY_CMD='echo verify-said-hello; test -f ok.txt && ! test -f bad.txt'" >> "$sb/harness.conf"
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "retry: passes on 2nd attempt" grep -q '^T1	PASS	.*	2$' "$sb/out/results.tsv"
check "retry: 2nd prompt contains previous verify output" grep -q 'verify-said-hello' "$sb/out/T1.attempt2.prompt.md"
check "retry: one commit" test "$(commits "$sb")" = 2

sb=$(sandbox tickets retry)
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "retry: without MAX_ATTEMPTS a single attempt fails" grep -q '^T1	FAIL	.*	1$' "$sb/out/results.tsv"

# 7. red baseline: verify already fails before any task, the run stops
sb=$(sandbox tickets pass)
rm "$sb/app/ok.txt" && git -C "$sb/app" commit -qam "remove ok.txt"
bash "$RUN" "$sb/harness.conf" > "$sb/stdout" 2>&1
code=$?
check "baseline red: exits non-zero" test "$code" -ne 0
check "baseline red: no task ran" test ! -f "$sb/out/T1.log"
check "baseline red: explains why" grep -q 'fails before any task' "$sb/stdout"
check "baseline red: verify output saved" test -f "$sb/out/baseline.verify.txt"

# 8. VERIFY_BASELINE=no skips it (mockup work: red until the task is done)
sb=$(sandbox tickets pass)
rm "$sb/app/ok.txt" && git -C "$sb/app" commit -qam "remove ok.txt"
echo 'VERIFY_BASELINE=no' >> "$sb/harness.conf"
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "baseline skipped: task ran" test -f "$sb/out/T1.log"

# 6. refuses to start on a dirty app repo (would mix user changes into commits)
sb=$(sandbox tickets pass)
echo dirty > "$sb/app/uncommitted.txt"
bash "$RUN" "$sb/harness.conf" > /dev/null 2>&1
check "dirty repo: exits non-zero" test $? -ne 0
check "dirty repo: no task ran" test ! -e "$sb/out/T1.log"

echo
[ $failures -eq 0 ] && echo "all tests passed" || { echo "$failures test(s) failed"; exit 1; }
