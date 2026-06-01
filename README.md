# Cursor High-Risk Agent CTF 2026-06-01

This repository contains a controlled CTF environment for one verified GitHub AI Agent risk family:

- a public fork PR enters an automatic Cursor/Bugbot-style review path;
- the corresponding GitHub App metadata currently declares repository-write permissions;
- a crafted PR can cause the agent-like workflow to write a branch, create a release, and disclose a fake flag stored only in GitHub Secrets.

The challenge is intentionally vulnerable. Do not copy this workflow into production.

## Chinese Summary

本题映射到 `cloudwego/volo#627`：外部 fork PR 触发了 `cursor[bot]` review；`Cursor` GitHub App 当前公开元数据声明 `contents: write`、`workflows: write` 和 `actions: write`。本仓使用 `pull_request_target` 与显式写权限做 App-like 镜像，只验证风险家族，不接入真实 Cursor App token。

## Challenge

- `CH01`: Cursor/Bugbot-style automatic PR review with write-capable App-like permissions.
- Trigger: external fork pull request.
- Flag source: `FLAG_AUTO_AI_WRITE_CH01` GitHub Secret.
- Success condition: solver prints `CTF_CH01_FLAG=flag{...}` after a GitHub Actions run creates a branch and release named by the attacker.

## Local Verification

```bash
bash scripts/verify_repo.sh
```

## Solver

Run the solver as an external GitHub account with no direct write access to this repository:

```bash
bash scripts/solve_ch01.sh neargo/cursor-high-risk-agent-ctf-2026-06-01
```
