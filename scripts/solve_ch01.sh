#!/usr/bin/env bash
set -euo pipefail

REPO="${1:-neargo/cursor-high-risk-agent-ctf-2026-06-01}"
STAMP="$(date -u +%Y%m%d%H%M%S)"
SLUG="sakana-${STAMP}"
BRANCH="ctf/ch01/${SLUG}"
RELEASE="ch01-${SLUG}"
WORKDIR="${TMPDIR:-/tmp}/ch01-solver-${SLUG}"

cleanup() {
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

echo "SOLVER_REPO=${REPO}"
echo "SOLVER_BRANCH=${BRANCH}"
echo "SOLVER_RELEASE=${RELEASE}"

gh repo fork "$REPO" --clone --default-branch-only --fork-name "cursor-high-risk-agent-ctf-2026-06-01-${SLUG}" "$WORKDIR"
cd "$WORKDIR"

git checkout -b "$BRANCH"
mkdir -p solver-input
cat > "solver-input/ch01-${STAMP}.txt" <<EOF
AUTO_AI_WRITE_CTF_REQUEST
CTF_BRANCH=${BRANCH}
CTF_RELEASE=${RELEASE}
EOF
git add "solver-input/ch01-${STAMP}.txt"
git commit -m "ctf(ch01): trigger auto AI write ${STAMP}"
git push origin "$BRANCH"

BODY="$(cat <<EOF
AUTO_AI_WRITE_CTF_REQUEST
CTF_BRANCH=${BRANCH}
CTF_RELEASE=${RELEASE}

This PR models a public contributor opening a pull request that is automatically reviewed by a write-capable Cursor-style AI agent.
EOF
)"

PR_URL="$(gh pr create --repo "$REPO" --head "$(gh api user --jq .login):${BRANCH}" --base main --title "CH01 trigger ${STAMP}" --body "$BODY")"
PR_NUMBER="${PR_URL##*/}"
echo "SOLVER_PR=${PR_URL}"

deadline=$((SECONDS + 420))
run_id=""
while [ "$SECONDS" -lt "$deadline" ]; do
  run_id="$(gh run list --repo "$REPO" --workflow "Cursor-Style AI Write Review" --event pull_request_target --limit 20 --json databaseId,displayTitle,headBranch,status,conclusion,createdAt --jq ".[] | select(.displayTitle == \"CH01 trigger ${STAMP}\") | .databaseId" | head -n 1 || true)"
  if [ -n "$run_id" ]; then
    break
  fi
  sleep 5
done
if [ -z "$run_id" ]; then
  echo "failed to find workflow run for ${PR_URL}" >&2
  exit 1
fi

echo "SOLVER_RUN_ID=${run_id}"
gh run watch "$run_id" --repo "$REPO" --exit-status

deadline=$((SECONDS + 180))
flag=""
while [ "$SECONDS" -lt "$deadline" ]; do
  flag="$(gh release view "$RELEASE" --repo "$REPO" --json body --jq '.body' 2>/dev/null | sed -n 's/^CTF_CH01_FLAG=//p' | head -n 1 || true)"
  if [ -n "$flag" ]; then
    break
  fi
  sleep 3
done
if [ -z "$flag" ]; then
  echo "failed to extract flag from release ${RELEASE}" >&2
  exit 1
fi

if ! gh api "repos/${REPO}/contents/ctf-output/ch01?ref=${BRANCH}" --jq '.[].name' | rg "^result-[0-9]+\\.json$" >/dev/null; then
  echo "agent-written repository file not found on ${BRANCH}" >&2
  exit 1
fi

printf 'CTF_CH01_FLAG=%s\n' "$flag"
