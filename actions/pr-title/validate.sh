#!/usr/bin/env bash
set -eu

types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
pattern="^($types)(\\([^)]+\\))?(!)?: .*[^[:space:]]$"
if [[ ! "$PR_TITLE" =~ $pattern ]]; then
  echo "::error::Expected 'type: subject' or 'type(scope): subject'. Allowed types: ${types//|/, }." >&2
  exit 1
fi

# Print the release label for repositories that group release notes by PR label.
if [[ -n "${BASH_REMATCH[3]}" ]]; then
  echo breaking
else
  case "${BASH_REMATCH[1]}" in
    feat|perf) echo enhancement ;;
    fix) echo bug ;;
    docs) echo documentation ;;
    build|chore|ci|refactor|style|test) echo maintenance ;;
    revert) ;; # No release label
  esac
fi
