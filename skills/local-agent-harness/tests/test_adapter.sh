#!/usr/bin/env bash
# Tests for adapters/claude-ollama.sh, with a stub `claude` that records its arguments.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ADAPTER="$HERE/../harness/adapters/claude-ollama.sh"
fails=0
check() { local name=$1; shift; if "$@"; then echo "ok   - $name"; else echo "FAIL - $name"; fails=$((fails+1)); fi; }

tmp=$(mktemp -d)
mkdir -p "$tmp/bin" "$tmp/work"
cat > "$tmp/bin/claude" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$STUB_ARGS"
STUB
chmod +x "$tmp/bin/claude"
echo "do it" > "$tmp/prompt.md"

run() { env -u AGENT_EFFORT PATH="$tmp/bin:$PATH" STUB_ARGS="$tmp/args" "$@" bash "$ADAPTER" "$tmp/prompt.md" "$tmp/work" "$tmp/log"; }

effort_is() { [ "$(grep -A1 -x -- '--effort' "$tmp/args" | tail -1)" = "$1" ]; }

run AGENT_EFFORT=low
check "effort: passes --effort low" grep -qx -- '--effort' "$tmp/args"
check "effort: value follows the flag" effort_is low

run
check "effort: default is low" effort_is low

run AGENT_EFFORT=default
check "effort: 'default' sends no --effort" bash -c "! grep -qx -- '--effort' '$tmp/args'"

[ $fails -eq 0 ] && echo "all tests passed" || { echo "$fails test(s) failed"; exit 1; }
