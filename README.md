# Skills (Deprecated)

> **DEPRECATED**: 本仓库已归档停止维护，已与 `prompts` 仓库合并迁移至统一的 `agent-hub` 仓库。请前往 `agent-hub` 使用 `scripts/sync.sh` 或 `scripts/skills.sh`。

一组让开发生活稍微轻松愉快点的 skills :D

## Install

```bash
# 安装到所有支持的 harnesses
scripts/skills.sh install

# 安装到指定的一个或多个 harness
scripts/skills.sh install claude codex
scripts/skills.sh install antigravity

# 卸载（默认全部，也可指定 harness）
scripts/skills.sh uninstall
scripts/skills.sh uninstall qoder qodercn
```

安装目标路径（均使用符号链接）：

- `codex`: `${CODEX_HOME:-$HOME/.codex}/skills`
- `antigravity`: `${ANTIGRAVITY_HOME:-${GEMINI_HOME:-$HOME/.gemini}/config}/skills`
- `qodercn`: `${QODERCN_CONFIG_DIR:-${QODERCN_HOME:-$HOME/.qodercn}}/skills`
- `qoder`: `${QODER_CONFIG_DIR:-${QODER_HOME:-$HOME/.qoder}}/skills`
- `claude`: `${CLAUDE_HOME:-$HOME/.claude}/skills`
- `opencode`: `${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}/skills`
- `pi`: `${PI_CODING_AGENT_DIR:-${PI_HOME:-$HOME/.pi/agent}}/skills`
- `kimi-code`: `${KIMI_HOME:-$HOME/.kimi}/skills`
- `zcode`: `${ZCODE_HOME:-$HOME/.zcode}/skills`

## Skills

- [Pagepack](docs/pagepack-quickstart.md): 为 management system frontend 项目生成并持续维护仓库本地的 `.codebase/` 运行时认知文档（bootstrap / 增量沉淀 / 完整性校验 / 机械化应用）。

