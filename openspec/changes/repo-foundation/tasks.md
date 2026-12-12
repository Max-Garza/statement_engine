# Tasks

## 1. Repository and toolchain

- [x] 1.1 Run `git init` on branch `main`, add the `.gitignore` (blocks `*.duckdb`, `*.parquet`, `data/*.csv`, `.env`, venvs, caches). Verify `git status` ignores a dummy `test.duckdb` and `.env`.
- [x] 1.2 Create `pyproject.toml` (pinned Python version; ruff, mypy, pytest, pytest-cov, pip-audit as dev deps) and commit the `uv` lockfile. Verify `uv sync --frozen` succeeds from a clean checkout.
- [x] 1.3 Create the layout: `src/billing_rules/{engine,store,audit,impact,auth}/__init__.py`, `app/`, `tests/`, `docs/`. Verify `python -c "import billing_rules"` works and `pytest` collects a placeholder smoke test that passes.
- [ ] 1.4 Configure ruff and mypy in `pyproject.toml`. Verify `ruff check .`, `ruff format --check .` and `mypy src` all pass on the skeleton.

## 2. CI and security scanning

- [ ] 2.1 Add `.github/workflows/ci.yml` with jobs for lint, types, tests with coverage, `pip-audit`, and `gitleaks`; pin all actions by commit SHA. Verify the workflow passes on a test PR and fails when a deliberate lint error is introduced.
- [ ] 2.2 Add a CI step that fails if blocked file types (`*.duckdb`, `*.parquet`, `.env`, `data/*.csv`) are tracked. Verify with a test branch that adds a dummy `.duckdb` file and confirm the job fails.
- [x] 2.3 Add pre-commit config (ruff, gitleaks) as a convenience. Verify `pre-commit run --all-files` passes, and document that CI remains the enforced gate.

## 3. Governance files

- [ ] 3.1 Add `.github/CODEOWNERS` covering `src/billing_rules/engine/`, `src/billing_rules/audit/`, `.github/`, and `openspec/specs/`, owned by `@Max-Garza`. Verify GitHub shows no CODEOWNERS syntax errors.
- [ ] 3.2 Add `.github/pull_request_template.md` with a change-control checklist (linked OpenSpec change, tests, no PHI/data, reviewer is not the author, rollback note). Verify a new PR pre-fills the template.
- [ ] 3.3 Add `scripts/apply_branch_protection.sh` (using `gh api`) enforcing: PRs required, 1+ non-author approval, CODEOWNERS review, required CI checks, up-to-date branch, resolved conversations, linear history, no force-push, admins included, and protected tag pattern `v*`. Verify by running it against the repo and confirming settings with `gh api repos/{owner}/{repo}/branches/main/protection`.
- [ ] 3.4 Verify enforcement end to end: attempt a direct push to `main` (must be rejected) and a self-approved PR (must be blocked from merging). Record the outcome in `docs/change-control.md`.

## 4. Releases

- [ ] 4.1 Add `.github/workflows/release.yml` triggered on `v*` tags that creates a GitHub Release with notes listing merged PRs and a link to the CI run for the tagged commit. Verify by cutting a `v0.0.1` tag on `main` and inspecting the generated release.
- [ ] 4.2 Verify tag protection: attempt to delete and re-point `v0.0.1` and confirm both are rejected.

## 5. Documentation

- [ ] 5.1 Write `docs/change-control.md` describing the two pipelines (rule changes as data via the app; code changes via Git), the PR and release procedure, the break-glass procedure, and a table mapping controls to HIPAA 164.312 and SOC 2 CC8.1 evidence. Verify every referenced command and file path exists by following the doc from a clean clone.
- [ ] 5.2 Write `README.md` with setup, test, and contribution steps. Verify a clean clone reaches a passing `pytest` run by following only the README.

## 6. Integration check

- [ ] 6.1 Land this change itself through the PR process (first PR is the documented bootstrap exception, later changes follow full rules). Verify the PR record shows CI green, a non-author approval, and a squash merge, then run `openspec validate repo-foundation` and confirm it passes.

## Workflow follow-up

- Create the second (reviewer) GitHub account and add it as a collaborator before tasks 3.3 and 3.4; these need a non-author approver.
- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
