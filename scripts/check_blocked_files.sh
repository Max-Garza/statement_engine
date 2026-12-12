#!/usr/bin/env bash
# Fail if any tracked file is a data/secret type that must never be committed.
set -euo pipefail
blocked=$(git ls-files | grep -E '(\.duckdb(\.wal)?$|\.parquet$|(^|/)\.env(\..*)?$|^data/.*\.csv$)' || true)
if [ -n "$blocked" ]; then
  echo "Blocked file types are tracked (data/PHI-mimicking artifacts must never be committed):"
  echo "$blocked"
  exit 1
fi
echo "No blocked file types tracked."
