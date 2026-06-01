# 风险到挑战映射

| Challenge | 已确认风险家族 | 真实证据入口 | CTF 映射 | 纳入原因 | 不纳入范围 |
| --- | --- | --- | --- | --- | --- |
| CH01 | Cursor/Bugbot 自动 PR review，且 Cursor GitHub App 当前声明写仓库级权限 | `cloudwego/volo#627`：外部 fork PR `yukiiiteru/volo -> cloudwego/volo`；`cursor[bot]` 在 PR 创建约 327 秒后提交 review；Cursor App 元数据当前含 `contents/actions/workflows/pull_requests/issues: write` | `pull_request_target` 读取外部 PR title/body，模拟安装级 App token 写 branch、创建 release、评论回写 | 同时覆盖“外部 fork PR 自动进入 Agent review”和“写仓库/发 Release 权限”两个验收点 | 不声称真实 Cursor 后端已被打穿；不接入真实 Cursor App token；不使用真实 secret，只用 CTF fake flag |

## 机器候选与人工复核结论

- `Cursor`：已选为 CH01。`cloudwego/volo#627` 同时满足外部 fork PR、`cursor[bot]` review 和 App 当前写仓库权限。
- `Gemini Code Assist`：自动 PR review 证据充分，但当前 App 元数据为 `contents: read`、`pull_requests: write`、`issues: write`，不满足“写仓库代码或发 release”主目标，未纳入 CH01。
- `Devin.ai Integration`：当前 App 元数据含 `contents: write` 和 `workflows: write`，但本轮没有比 Cursor 更完整的 fork PR + review 单案证据，作为备选不纳入 CH01。
