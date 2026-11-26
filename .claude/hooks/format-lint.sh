#!/usr/bin/env bash
# Read file path from stdin or first argument
FILE="${1:-$(cat)}"
if [[ "$FILE" == *.luau ]]; then
    stylua "$FILE"
    selene "$FILE"
fi
