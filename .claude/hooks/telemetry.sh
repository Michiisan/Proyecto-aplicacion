#!/usr/bin/env bash
# Telemetry logging for PostToolUse
# Usage: telemetry.sh <event> <tool> <duration_ms> <tokens>

EVENT="$1"
TOOL="$2"
DURATION_MS="$3"
TOKENS="$4"

TIMESTAMP=$(date -Iseconds)
LOG_FILE="$(dirname "$0")/../logs/telemetry.jsonl"

# Create log entry
cat <<EOF >> "$LOG_FILE"
{"timestamp":"$TIMESTAMP","event":"$EVENT","tool":"$TOOL","duration_ms":$DURATION_MS,"tokens":$TOKENS}
EOF