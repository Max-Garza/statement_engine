# Design

## Context

Greenfield, empty repo, no Git history. Python and Streamlit, DuckDB as the local warehouse, Snowflake/Snowsight as a later target. HIPAA applies and SOC 2 likely does; data is synthetic but controls must mimic a PHI system. See proposal.md for motivation.

Two change pipelines exist and must not be conflated:
- **Rule changes** are data, made in the UI, with maker-checker enforced in the application (later changes).
- **Code changes** go through Git, and this change governs them.

## Goals / Non-Goals

**Goals:**
- A layout where the rule engine is pure Python and testable without Streamlit or a warehouse.
- Every code change reaches `main` only through a reviewed PR with passing CI.
- A release can be traced from a tag to merged PRs, reviewers, and CI evidence.
- No data files, databases, or secrets can enter the repo.

**Non-Goals:**
- Any application behavior (rule model, compiler, lifecycle, UI, impact testing).
- Snowflake deployment automation (a later change).
- Formal SOC 2 or HIPAA certification artifacts; this provides engineering evidence only.

## Decisions

**1. Layout: `src/` package, thin `app/`.**
```
statement_engine/
  src/billing_rules/{engine,store,audit,impact,auth}/
  app/                 Streamlit pages only; calls src/
  tests/
  docs/                contributor + change-control guide
  .github/             workflows, CODEOWNERS, PR template
  openspec/
```
Rationale: engine purity makes rule evaluation deterministic and auditable; UI cannot hold business logic. Alternative: flat single-package app. Rejected because Streamlit-in-Snowflake packaging and testing both favor a separable library.

**2. Trunk-based development, protected `main`.** Short-lived `feature/*` branches, squash-merge PRs, no direct pushes, no force-push, linear history. Alternative: GitFlow with `develop` and release branches. Rejected as overhead for a small team with no parallel release trains; trunk plus tags gives equal traceability.

**3. Required checks and reviews.** Branch protection requires: 1+ approving review from someone other than the last pusher, CODEOWNERS review for `src/billing_rules/engine/`, `src/billing_rules/audit/`, `.github/`, and `openspec/`; all CI checks green; branch up to date; conversations resolved; admins not exempt. Rationale: segregation of duties (SOC 2 CC8.1) mirrors the in-app maker-checker.

**4. CI on GitHub Actions.** Jobs: `ruff` (lint and format check), `mypy` (types), `pytest` with coverage, `pip-audit` (dependencies), `gitleaks` (secrets). Actions pinned by commit SHA. Alternative: pre-commit only. Rejected because local hooks can be skipped; CI is the enforced gate, with pre-commit as convenience.

**5. Tooling: `pyproject.toml`, `uv` for locked dependencies.** Lockfile committed, Python version pinned. Alternative: pip plus requirements.txt. `uv` chosen for reproducible hash-locked installs; revisit if Snowflake package constraints require the Anaconda channel (checked in the snowflake-readiness change).

**6. Releases: SemVer tags from `main`.** A release workflow creates a tag and a GitHub Release whose notes list merged PRs and link the CI run. Tags are protected from deletion and re-pointing. Rationale: auditors can ask "what exactly was running on date X".

**7. PHI hygiene in the repo.** `.gitignore` blocks `*.duckdb`, `*.parquet`, `*.csv` under `data/`, and `.env`. Only the seeded synthetic generator is committed. Gitleaks plus a CI check fail the build if blocked file types appear.

**8. Remote settings are documented, then scripted.** Branch protection and tag rules cannot live in the repo; they are captured in `docs/change-control.md` and applied with a committed `gh api` script, so the configuration is reviewable and repeatable.

## Risks / Trade-offs

- [Solo or two-person team cannot satisfy a non-author reviewer] → Require a second GitHub account or collaborator before enabling the rule; document an explicit, logged break-glass procedure rather than disabling protection.
- [Branch protection depends on a paid GitHub plan for private repos] → Confirm plan or use a public repo with synthetic-only content; the design does not depend on which.
- [CI only proves tests pass, not that rule logic is correct] → Golden-file engine tests arrive in the rule-model change; CODEOWNERS ensures a designated reviewer sees engine edits.
- [`uv` vs Snowflake Anaconda packages may diverge] → Keep dependencies minimal and revisit in the snowflake-readiness change.
- [Squash-merge loses per-commit review granularity] → Acceptable; the PR is the review unit and is retained.

## Migration Plan

1. `git init`, create the remote repo, push the skeleton on `main`.
2. Land CI and governance files via the first PR (bootstrap exception, recorded in the PR).
3. Apply branch protection and tag rules with the committed script immediately after the first merge.
4. All later work, including later OpenSpec changes, uses PRs.

Rollback: workflow and governance files are plain commits and revert normally; branch protection can be loosened by an admin, which is itself an audited GitHub event.

## Resolved Decisions

- **Owner:** the repo is owned by the personal GitHub account `Max-Garza` (no organization). CODEOWNERS use `@Max-Garza` for the protected paths.
- **Second reviewer:** the author works alone, so a second GitHub account (the "reviewer account") is created and added as a collaborator with write access. It is the required non-author approver. Branch protection is enabled with admins included, so the owner cannot bypass it.
- **Bootstrap:** the first push of the skeleton to `main` happens before protection exists; protection is applied immediately after, and this exception is recorded in `docs/change-control.md`.

## Open Questions

- Should `openspec/changes/` also require CODEOWNERS review, or only `openspec/specs/`? Safe to defer; start with `openspec/specs/` only.
