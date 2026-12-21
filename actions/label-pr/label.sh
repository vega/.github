#!/usr/bin/env bash
set -euo pipefail

# Fork runs can have an empty workflow_run.pull_requests array. Look up the
# open PR by branch and verify its current head before applying a label.
run=$(jq -e '.workflow_run | select(.event == "pull_request" and .conclusion == "success")' "$GITHUB_EVENT_PATH")
head=$(jq -r '.head_repository.owner.login + ":" + .head_branch' <<< "$run")
pr=$(gh api --method GET "repos/$GITHUB_REPOSITORY/pulls" -f state=open -f head="$head" |
  jq -c --argjson run "$run" 'first(.[] | select(
    .head.repo.id == $run.head_repository.id and .head.ref == $run.head_branch and .head.sha == $run.head_sha
  ))')
[[ -n "$pr" ]] || exit 0

number=$(jq -r .number <<< "$pr")
export PR_TITLE
PR_TITLE=$(jq -r .title <<< "$pr")
label=$(bash "$GITHUB_ACTION_PATH/../pr-title/validate.sh")
if [[ -n "$label" ]]; then
  gh api --silent "repos/$GITHUB_REPOSITORY/issues/$number/labels" -f "labels[]=$label"
fi
