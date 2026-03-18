#!/usr/bin/env bash
# Ralph - OpenCode + docs agent loop
# Usage:
#   ./ralph.sh [max_iterations] [module_key]
#
# Example:
#   ./ralph.sh 12 auth

set -euo pipefail

MAX_ITERATIONS="${1:-10}"
MODULE_KEY="${2:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PROMPT_FILE="$SCRIPT_DIR/prompt.md"
STATE_DIR="$SCRIPT_DIR/docs/_state"
COVERAGE_FILE="$STATE_DIR/coverage.json"
LOG_FILE="$STATE_DIR/ralph.log"

# Change these to match your setup
OPENCODE_BIN="${OPENCODE_BIN:-opencode}"
DOCS_AGENT="${DOCS_AGENT:-docs}"
MODEL="${MODEL:-}"

mkdir -p "$STATE_DIR"

# Bootstrap coverage.json if missing
if [[ ! -f "$COVERAGE_FILE" ]]; then
  cat > "$COVERAGE_FILE" <<'JSON'
{
  "version": 1,
  "root": "repo",
  "nodes": {
    "repo": {
      "type": "repository",
      "path": ".",
      "status": "planned",
      "review_status": "not_started",
      "children": []
    }
  }
}
JSON
fi

# Basic validation
if [[ ! -f "$PROMPT_FILE" ]]; then
  echo "Missing $PROMPT_FILE"
  exit 1
fi

if ! command -v "$OPENCODE_BIN" >/dev/null 2>&1; then
  echo "OpenCode CLI not found: $OPENCODE_BIN"
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required for coverage.json checks"
  exit 1
fi

echo "Starting Ralph with OpenCode"
echo "Max iterations: $MAX_ITERATIONS"
echo "Docs agent: $DOCS_AGENT"
[[ -n "$MODULE_KEY" ]] && echo "Module key: $MODULE_KEY"
echo "Coverage file: $COVERAGE_FILE"

append_log() {
  {
    echo
    echo "============================================================"
    echo "[$(date -Iseconds)] $*"
    echo "============================================================"
  } >> "$LOG_FILE"
}

module_complete() {
  local module_key="$1"
  jq -e --arg k "module:${module_key}" '
    .nodes[$k]
    and .nodes[$k].status == "complete"
    and .nodes[$k].review_status == "approved"
  ' "$COVERAGE_FILE" >/dev/null 2>&1
}

repo_complete() {
  jq -e '
    .nodes["repo"]
    and .nodes["repo"].status == "complete"
    and .nodes["repo"].review_status == "approved"
  ' "$COVERAGE_FILE" >/dev/null 2>&1
}

build_iteration_prompt() {
  local iteration="$1"

  cat <<EOF
You are running inside a Ralph loop for recursive wiki-style documentation generation.

Follow AGENTS.md and the docs workflow defined in this repo, including:
- the docs agent behavior
- the docs command workflow
- coverage-driven, fractal execution using docs/_state/coverage.json

Current iteration: $iteration
Max iterations: $MAX_ITERATIONS

Rules:
- Use docs/_state/coverage.json as the source of truth.
- Operate on the deepest actionable node.
- Update coverage.json after every meaningful change.
- Prefer improving existing docs over rewriting them.
- Use Mermaid diagrams where AGENTS.md says they add value.
- Perform generation, review, and drift handling as needed.
- If the target module is complete, return the completion promise.

EOF

  if [[ -n "$MODULE_KEY" ]]; then
    cat <<EOF
Target module key: $MODULE_KEY

Completion condition for this run:
- node "module:$MODULE_KEY" has status = complete
- node "module:$MODULE_KEY" has review_status = approved

EOF
  else
    cat <<'EOF'
Completion condition for this run:
- root repo node has status = complete
- root repo node has review_status = approved

EOF
  fi

  echo "Task prompt follows:"
  echo
  cat "$PROMPT_FILE"
}

echo "Starting Ralph – Max iterations: $MAX_ITERATIONS"
append_log "Ralph started"

for i in $(seq 1 "$MAX_ITERATIONS"); do
  echo
  echo "═══════════════════════════════════════════════════════"
  echo "  Ralph Iteration $i of $MAX_ITERATIONS"
  echo "═══════════════════════════════════════════════════════"

  TMP_OUTPUT="$(mktemp)"

  RUN_ARGS=(run --command docs)
  RUN_ARGS+=(--agent "$DOCS_AGENT")

  if [[ -n "$MODEL" ]]; then
    RUN_ARGS+=(--model "$MODEL")
  fi

  ITERATION_PROMPT="$(build_iteration_prompt "$i")"

  echo
  echo ">>> Running OpenCode at $(date)"
  append_log "Iteration $i started"

  # Retry loop
  while true; do
    if printf '%s\n' "$ITERATION_PROMPT" \
      | "$OPENCODE_BIN" "${RUN_ARGS[@]}" 2>&1 \
      | tee "$TMP_OUTPUT" | tee -a "$LOG_FILE"; then
      break
    else
      echo
      echo "⚠️ OpenCode exited with an error."
      echo "Waiting 60 seconds before retry..."
      append_log "Iteration $i failed; retrying in 60 seconds"
      sleep 60
    fi
  done

  OUTPUT="$(cat "$TMP_OUTPUT")"
  rm -f "$TMP_OUTPUT"

  # Primary completion check: coverage.json
  if [[ -n "$MODULE_KEY" ]]; then
    if module_complete "$MODULE_KEY"; then
      echo
      echo "🎉 Ralph completed module: $MODULE_KEY"
      append_log "Module $MODULE_KEY complete at iteration $i"
      exit 0
    fi
  else
    if repo_complete; then
      echo
      echo "🎉 Ralph completed repository documentation"
      append_log "Repository complete at iteration $i"
      exit 0
    fi
  fi

  # Fallback completion check: promise token
  if echo "$OUTPUT" | grep -Eq '<promise>DOCS_.*_COMPLETE</promise>|<promise>COMPLETE</promise>'; then
    echo
    echo "🎉 Ralph reported completion via promise token"
    append_log "Promise completion at iteration $i"
    exit 0
  fi

  echo
  echo "Iteration $i complete. Continuing..."
  append_log "Iteration $i complete"
  sleep 2
done

echo
echo "⚠️ Ralph reached max iterations ($MAX_ITERATIONS) without completing all tasks."
echo "Check $COVERAGE_FILE and $LOG_FILE for status."
append_log "Max iterations reached without completion"
exit 1
