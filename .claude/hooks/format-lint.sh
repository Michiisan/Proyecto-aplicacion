#!/usr/bin/env bash
# Auto-format + lint on Write/Edit (multi-language)
FILE="${1:-$(cat)}"

case "$FILE" in
  *.js|*.ts|*.jsx|*.tsx)  prettier --write "$FILE" 2>/dev/null && eslint "$FILE" 2>/dev/null ;;
  *.py)                   ruff format "$FILE" 2>/dev/null && ruff check "$FILE" 2>/dev/null ;;
  *.rs)                   rustfmt "$FILE" 2>/dev/null && cargo clippy --quiet 2>/dev/null ;;
  *.go)                   gofmt -w "$FILE" 2>/dev/null && go vet "$FILE" 2>/dev/null ;;
  *.lua|*.luau)           stylua "$FILE" 2>/dev/null && selene "$FILE" 2>/dev/null ;;
  *.sh)                   shfmt -w "$FILE" 2>/dev/null && shellcheck "$FILE" 2>/dev/null ;;
  *.md)                   prettier --write "$FILE" 2>/dev/null ;;
  *)                      echo "No formatter for $FILE" ;;
esac