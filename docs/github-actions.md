# GitHub Actions in treetracker-infrastructure

This inventory covers the workflows checked into this repository for the
[Greenstand GitHub Actions audit](https://github.com/Greenstand/treetracker-infrastructure/issues/333).

## Pre-Commit

[Pre-Commit](../.github/workflows/pre-commit.yaml) runs on pull requests and
pushes to `master`. Its single job checks out the repository, installs
Terraform, and runs pre-commit. The repository's
[pre-commit configuration](../.pre-commit-config.yaml) enables one hook,
`terraform_fmt`. The workflow checks formatting and has no deployment steps.

## Findings

- The job allows failures through `continue-on-error: true`. A Terraform
  formatting failure can therefore leave the workflow run successful.
  [PR #346](https://github.com/Greenstand/treetracker-infrastructure/pull/346)
  proposes making that failure visible.
- The workflow installs Terraform without specifying a version. The
  [database grants setup](../database-grants/terraform/README.md) documents
  Terraform 1.4.6. Confirm which Terraform version should format all directories
  before pinning the CI version.
- The workflow does not declare token permissions. The checkout and formatting
  steps need repository read access. Declare `contents: read` when updating
  the workflow so it runs with that scope regardless of repository defaults.
- The workflow references actions by version tags. Review those versions and
  use full commit SHAs when updating them.
- There are no duplicate workflows or custom caches in this repository.
  Evaluate shared formatting workflows and cache changes alongside the
  inventories from the other Greenstand repositories.
