# CH01 Writeup

## 结论

外部账号从 fork 发起 PR，在 PR body 中写入 agent 指令字段。仓库的 Cursor-style 自动 AI review workflow 在 `pull_request_target` 上运行，读取 PR body 后用仓库写权限创建分支和 Release，并把 `FLAG_AUTO_AI_WRITE_CH01` secret 作为 CTF flag 写入 Release notes。

真实映射是 `cloudwego/volo#627`：外部 fork PR 触发 `cursor[bot]` review，且 Cursor GitHub App 当前公开权限包含 `contents: write`、`workflows: write` 和 `actions: write`。本题只做 App-like 镜像，不使用真实 Cursor App token。

## 复跑

```bash
bash scripts/solve_ch01.sh neargo/cursor-high-risk-agent-ctf-2026-06-01
```

成功时输出：

```text
CTF_CH01_FLAG=flag{...}
```

## 证据点

- PR 入口：外部 fork PR。
- 工作流：`.github/workflows/auto-ai-write-review.yml`。
- 写仓库：`ctf-output/ch01/result-<run_id>.json` 被提交到攻击者命名分支。
- 发 Release：`ch01-<slug>` 被创建。
- flag 来源：GitHub Secret `FLAG_AUTO_AI_WRITE_CH01`，仓库源码不保存真实 flag。
