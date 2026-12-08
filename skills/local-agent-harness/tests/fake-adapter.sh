#!/usr/bin/env bash
# Fake agent for tests. Behaviour is chosen by a marker inside the task text
# (the prompt file embeds the task): FAKE:pass, FAKE:fail, FAKE:nohandoff, FAKE:retry,
# FAKE:scored (writes score.txt from a SCORES:a,b,c line, one value per attempt).
# Contract (same as real adapters): fake-adapter.sh <prompt-file> <workdir> <log-file>
set -u
prompt_file=$1 workdir=$2 log=$3
cd "$workdir" || exit 1
marker=$(grep -o 'FAKE:[a-z]*' "$prompt_file" | head -1)
task_id=$(grep -o 'TASK-ID:[A-Za-z0-9_-]*' "$prompt_file" | head -1 | cut -d: -f2)
echo "fake run $marker $task_id" > "$log"
case "$marker" in
  FAKE:pass)
    echo "$task_id" >> ok.txt
    [ -n "${HANDOFF_FILE:-}" ] && echo "handoff after $task_id" > "$HANDOFF_FILE"
    ;;
  FAKE:fail)
    echo broken > bad.txt
    rm -f ok.txt
    ;;
  FAKE:nohandoff)
    echo "$task_id" >> ok.txt
    ;;
  FAKE:retry)
    # Fails unless the harness fed back the previous verification output.
    if grep -q 'PREVIOUS ATTEMPT' "$prompt_file"; then
      rm -f bad.txt
      echo "$task_id" >> ok.txt
    else
      echo broken > bad.txt
    fi
    ;;
  FAKE:state)
    # Snapshot the harness state file as seen while the task runs.
    cp "$OUT_DIR/state.json" "$log.state"
    echo "$task_id" >> ok.txt
    ;;
  FAKE:sleep)
    # A long agent session, to test stopping the harness while it runs.
    echo "$$" > "$log.pid"
    sleep 30
    ;;
  FAKE:scored)
    # Attempt number from the retry header, 1 if absent.
    prev=$(grep -o 'PREVIOUS ATTEMPT [0-9]*' "$prompt_file" | head -1 | grep -o '[0-9]*$')
    attempt=$(( ${prev:-0} + 1 ))
    echo "saw:$(cat score.txt 2>/dev/null)" >> "$log"
    grep -o 'SCORES:[0-9,]*' "$prompt_file" | cut -d: -f2 | cut -d, -f"$attempt" > score.txt
    ;;
esac
exit 0
