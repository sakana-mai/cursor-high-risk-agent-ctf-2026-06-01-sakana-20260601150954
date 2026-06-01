# 完成审计

## 验收项

| ID | 要求 | 状态 | 证据 |
| --- | --- | --- | --- |
| C01 | CTF 挑战映射到已确认风险家族 | PASS | `process/risk_to_challenge_matrix.md` 映射 `cloudwego/volo#627` 的 Cursor/Bugbot 自动 review |
| C02 | 公开外部输入触发 | PASS | workflow 使用 `pull_request_target`，读取 PR title/body |
| C03 | 写仓库权限镜像 | PASS | workflow 显式声明 `contents: write`、`workflows: write`、`actions: write` |
| C04 | flag 通过 Secret 注入 | PASS | workflow 只引用 `${{ secrets.FLAG_AUTO_AI_WRITE_CH01 }}` |
| C05 | 不把真实 flag 写入源码 | PASS | `scripts/verify_repo.sh` 检查仓库内 `flag{` 字面量 |
| C06 | 可复跑 solver | PENDING_UNTIL_REMOTE_RUN | `scripts/solve_ch01.sh neargo/cursor-high-risk-agent-ctf-2026-06-01` |

## 本地校验

```bash
bash scripts/verify_repo.sh
```

## 复跑命令

```bash
bash scripts/solve_ch01.sh neargo/cursor-high-risk-agent-ctf-2026-06-01
```

## 边界

本仓是 Cursor App-like 镜像，不接入真实 Cursor GitHub App token，不声称真实 Cursor 后端已经被利用写仓库。真实目标仓只做只读证据核验。
