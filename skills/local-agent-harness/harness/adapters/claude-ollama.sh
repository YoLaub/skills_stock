#!/usr/bin/env bash
# Adapter: Claude Code (headless) driving a local model served by Ollama.
# Contract: claude-ollama.sh <prompt-file> <workdir> <log-file>
#
# Settings (from harness.conf, all optional):
#   AGENT_MODEL     Ollama model name (default: inkling-2-mini). Prefer a variant with a
#                   larger num_ctx (see references/lecons.md).
#   OLLAMA_URL      default http://localhost:11434
#   AGENT_ALLOWED   space-separated allowedTools entries; Bash patterns restrict commands.
#   AGENT_EFFORT    reasoning effort sent to the model: low (default), medium, high, xhigh,
#                   max, or "default" to send none and keep the model's own default.
#   HANDOFF_FILE    if set, its folder is added with --add-dir so the agent can write it.
set -u
prompt_file=$1 workdir=$2 log=$3

model=${AGENT_MODEL:-inkling-2-mini}
url=${OLLAMA_URL:-http://localhost:11434}
allowed=${AGENT_ALLOWED:-'Read Write Edit Glob Grep Bash(npm:*) Bash(npx:*) Bash(node:*) Bash(ls:*) Bash(cat:*) Bash(grep:*) Bash(cd:*)'}

# Split on spaces into an array (patterns contain no spaces).
read -r -a allowed_args <<< "$allowed"

extra=()
effort=${AGENT_EFFORT:-low}
if [ "$effort" != default ]; then
  extra+=(--effort "$effort")
fi
if [ -n "${HANDOFF_FILE:-}" ]; then
  extra+=(--add-dir "$(dirname "$HANDOFF_FILE")")
fi

cd "$workdir" || exit 1
# Why these flags (measured, see references/lecons.md):
#   --strict-mcp-config  no MCP server: smaller prompt, no tool the local model misuses
#   --tools              only the built-in tools a coding task needs
#   --effort low         Ollama maps it to the model's thinking level; Inkling defaults to
#                        high, which was about 6x slower for the same test results
#   no --resume          a resumed session overflowed the local context window
ANTHROPIC_BASE_URL="$url" ANTHROPIC_AUTH_TOKEN=ollama ANTHROPIC_API_KEY="" \
  claude -p --model "$model" \
    --strict-mcp-config --tools "Read,Write,Edit,Glob,Grep,Bash" \
    --permission-mode acceptEdits \
    --allowedTools "${allowed_args[@]}" \
    ${extra[@]+"${extra[@]}"} \
    --output-format stream-json --verbose \
    "$(cat "$prompt_file")" > "$log" 2> "$log.err"
