#!/usr/bin/env bash
# Apply branch and tag protection to the GitHub repo. Idempotent for branch protection.
# Usage: scripts/apply_branch_protection.sh <owner/repo>
# Requires: gh CLI authenticated as a repo admin; the reviewer account already added
# as a collaborator and listed in CODEOWNERS.
set -euo pipefail
REPO="${1:?usage: $0 <owner/repo>}"

gh api -X PUT "repos/${REPO}/branches/main/protection" --input - <<JSON
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["lint", "types", "tests", "dependency-audit", "secret-scan", "blocked-files"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "require_code_owner_reviews": true,
    "dismiss_stale_reviews": true,
    "require_last_push_approval": true
  },
  "restrictions": null,
  "required_linear_history": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
JSON

# Tag protection: version tags cannot be deleted or re-pointed.
if ! gh api "repos/${REPO}/rulesets" --jq '.[].name' | grep -qx 'protect-release-tags'; then
  gh api -X POST "repos/${REPO}/rulesets" --input - <<JSON
{
  "name": "protect-release-tags",
  "target": "tag",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["refs/tags/v*"], "exclude": [] } },
  "rules": [ { "type": "deletion" }, { "type": "update" }, { "type": "non_fast_forward" } ]
}
JSON
fi
echo "Protection applied to ${REPO}."
