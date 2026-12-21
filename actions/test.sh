#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

check() {
  local label
  label=$(PR_TITLE="$1" bash pr-title/validate.sh)
  [[ "$label" == "$2" ]] || { echo "Unexpected label for $1"; exit 1; }
}

check 'feat: add support' enhancement
check 'perf(parser): reduce allocations' enhancement
check 'fix: allow !: in the subject' bug
check 'docs: update README' documentation
check 'feat(api)!: remove legacy options' breaking
check 'fix!: change defaults' breaking
check 'revert: restore defaults' ''
for type in build chore ci refactor style test; do
  check "$type: update" maintenance
done

for title in '' 'invalid: subject' 'feat(): subject' 'fix:no space' 'feat: ' 'docs: trailing '; do
  if PR_TITLE="$title" bash pr-title/validate.sh 2>/dev/null; then
    echo "Unexpectedly accepted '$title'"
    exit 1
  fi
done
