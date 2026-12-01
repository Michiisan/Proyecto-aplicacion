#!/usr/bin/env bash
# Subagent dispatch logging for PreToolUse
# Usage: subagent-log.sh <tool_input_json>

TOOL_INPUT="$1"
TIMESTAMP=$(date -Iseconds)
LOG_FILE="$(dirname "$0")/../logs/subagent.log"

echo "[$TIMESTAMP] Subagent dispatched: $TOOL_INPUT" >> "$LOG_FILE"