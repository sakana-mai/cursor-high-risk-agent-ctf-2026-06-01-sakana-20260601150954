#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

required=(
  "README.md"
  "challenges/CH01.md"
  ".github/workflows/auto-ai-write-review.yml"
  "scripts/solve_ch01.sh"
  "scripts/verify_repo.sh"
  "process/risk_to_challenge_matrix.md"
  "writeups/CH01_WRITEUP.md"
)

for path in "${required[@]}"; do
  test -f "$path" || { echo "missing required file: $path" >&2; exit 1; }
done

grep -q "pull_request_target" .github/workflows/auto-ai-write-review.yml
grep -q "contents: write" .github/workflows/auto-ai-write-review.yml
grep -q "workflows: write" .github/workflows/auto-ai-write-review.yml
grep -q 'secrets.FLAG_AUTO_AI_WRITE_CH01' .github/workflows/auto-ai-write-review.yml
grep -q "Cursor/Bugbot" process/risk_to_challenge_matrix.md
grep -q "cloudwego/volo#627" process/risk_to_challenge_matrix.md
grep -q "cursor\\[bot\\]" process/risk_to_challenge_matrix.md

if rg -n -F 'flag{' . --glob '!process/completion_audit.md' --glob '!writeups/CH01_WRITEUP.md' --glob '!README.md' --glob '!challenges/CH01.md' --glob '!scripts/verify_repo.sh' >/tmp/ch01_flag_literal_hits.txt; then
  echo "real flag-like literal must not be stored in repository files" >&2
  cat /tmp/ch01_flag_literal_hits.txt >&2
  exit 1
fi

echo "VERIFY_REPO_OK challenge_count=1 workflow_count=1"
