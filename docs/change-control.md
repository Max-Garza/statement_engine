# Change control

This project mimics a system that handles PHI (HIPAA applies; SOC 2 likely). All data is
synthetic. Controls are built as if it were real.

## Two change pipelines

| Pipeline | What changes | Where it happens | Approval |
|---|---|---|---|
| Rule changes (data) | Billing rules | The Streamlit app (later changes) | Maker-checker in the app: approver is not the author |
| Code changes (software) | Python, CI, docs | Git pull requests | One non-author approval, code-owner review on protected paths, required CI |

## Code change procedure

1. Branch from `main`: `feature/<short-name>`.
2. Open a PR; fill in the PR template (linked OpenSpec change, checklist, rollback).
3. CI must pass: `lint`, `types`, `tests`, `dependency-audit`, `secret-scan`, `blocked-files`.
4. A reviewer who is not the author approves (a code owner for protected paths).
5. Squash-merge. No direct pushes, force-pushes, or branch deletion on `main`.

## Release procedure

1. From up-to-date `main`: `git tag vX.Y.Z && git push origin vX.Y.Z`.
2. The `Release` workflow creates a GitHub Release listing the squash-merged PRs and the commit.
3. Version tags (`v*`) cannot be deleted or re-pointed (tag ruleset).

## Roles and accounts

- Owner/author: `Max-Garza`.
- Reviewer: a separate GitHub account added as a collaborator. It must also be listed in
  `.github/CODEOWNERS`, because the author cannot approve their own PR.

## Bootstrap exception

The first push of the skeleton to `main` happens before branch protection exists.
Protection is applied immediately afterwards with `scripts/apply_branch_protection.sh`.
All later changes follow the full procedure.

## Break-glass

Only for production-impacting emergencies. An admin temporarily relaxes the rule in GitHub
settings (an audited GitHub event), merges the fix, restores protection with the script, and
opens a follow-up PR documenting the reason and reviewer sign-off within one business day.

## Control to evidence map

| Control | Evidence | HIPAA 164.312 | SOC 2 |
|---|---|---|---|
| Independent review of changes | PR approvals, CODEOWNERS | (b) Audit controls | CC8.1 |
| Tested before release | CI run per PR | (c)(1) Integrity | CC8.1 |
| Traceable releases | Signed tag, release notes, CI link | (b) Audit controls | CC8.1 |
| No PHI or secrets in repo | `.gitignore`, gitleaks, blocked-files check | (a)(1) Access control | CC6.1 |
| Dependency vulnerabilities | `pip-audit` in CI | (c)(1) Integrity | CC7.1 |

## Enforcement verification record

_To be filled in after branch protection is applied (task 3.4):_ direct push to `main`
rejected: ___; self-approved PR blocked: ___.
