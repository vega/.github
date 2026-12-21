# Pull request titles

Use this workflow to validate Conventional Commit titles. It reads the title from
the event. It needs no checkout, secrets, or token permissions.

```yaml
name: Lint PR

on:
  pull_request:
    types: [opened, edited, reopened, synchronize]

permissions: {}

jobs:
  main:
    name: Validate PR title
    runs-on: ubuntu-latest
    steps:
      - uses: vega/.github/actions/pr-title@main
```

Keep the job name if branch protection requires `Validate PR title`. Examples
include `fix: handle missing values` and `feat(api)!: remove deprecated options`.

## Optional release labels

Repositories that group release notes by label can add this separate workflow.
It runs from the default branch after validation succeeds, including for forks.
It reads the current title from GitHub and never checks out the PR or consumes
artifacts. Pin the action to a reviewed commit when granting write access.

```yaml
name: Label PR

on:
  workflow_run:
    workflows: [Lint PR]
    types: [completed]

permissions:
  pull-requests: write

jobs:
  label:
    if: github.event.workflow_run.event == 'pull_request' && github.event.workflow_run.conclusion == 'success'
    runs-on: ubuntu-latest
    steps:
      - uses: vega/.github/actions/label-pr@<reviewed-commit-sha>
```

Breaking changes receive `breaking`. Otherwise, features and performance changes
receive `enhancement`, fixes receive `bug`, and docs receive `documentation`.
Other supported types receive `maintenance`, except `revert`, which adds no label.
Existing labels are preserved.
