# Proposal

## Why

The billing rule engine will handle logic that mimics PHI-governed systems (HIPAA, likely SOC 2). Auditors expect change management evidence: who changed what, who independently reviewed it, what tests passed, and exactly what was released. The repository is empty today, so these controls can be built in from the first commit instead of retrofitted. Every later change (rule model, lifecycle, UI, impact testing, Snowflake readiness) will be built under them.

## What Changes

- Establish the project layout: pure-Python engine separated from Streamlit UI, storage, audit, and impact modules, plus `tests/`.
- Initialize Git with a trunk-based flow: protected `main`, short-lived feature branches, pull requests only.
- Add GitHub governance files: `CODEOWNERS` (engine and audit paths require designated reviewers), a PR template with a change-control checklist, and branch protection settings documented as code/runbook.
- Add CI: lint, type check, tests, dependency and secret scanning. All required before merge.
- Add release tagging: semantic version tags cut from `main`, with a release record tying the tag to the merged PRs and CI run.
- Add repo hygiene for PHI-mimicking work: `.gitignore` for data files and DuckDB databases, secret scanning, and a rule that data is never committed (only the synthetic generator is).
- Pin dependencies and set the Python toolchain (version, formatter, linter, test runner).
- Document the two change pipelines (rule changes as data, code changes via Git) in a short contributor/compliance guide.

No application behavior is added. Rule model, compiler, lifecycle, UI and impact testing are separate later changes.

## Capabilities

### New Capabilities
<!-- None. This change is repository tooling and process. It adds no product behavior; the controls it establishes are verified by CI and branch protection, not by application specs. -->

### Modified Capabilities
<!-- None. -->

## Impact

- New: repository skeleton, `pyproject.toml`, CI workflow, `CODEOWNERS`, PR template, contributor/compliance guide.
- No runtime code, APIs, or data stores yet.
- Requires a GitHub repository with branch protection enabled (admin setting on the remote, which cannot be committed as a file and must be applied manually or via `gh api`).
- Dependencies introduced at the tooling level only (linter, type checker, test runner, scanners).
