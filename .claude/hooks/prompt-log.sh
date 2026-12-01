#!/usr/bin/env bash
# User prompt logging for UserPromptSubmit
# Usage: prompt-log.sh <user_prompt>

USER_PROMPT="$1"
TIMESTAMP=$(date -Iseconds)
LOG_FILE="$(dirname "$0")/../logs/prompts.log"

echo "[$TIMESTAMP] User: $USER_PROMPT" >> "$LOG_FILE"