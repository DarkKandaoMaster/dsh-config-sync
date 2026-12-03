---
name: dsh-config-sync
description: 把 Claude Code 的全局配置同步给本机的 DeepSeek Harness（dsh）：全局 ~/.claude/CLAUDE.md 改写后复制成 ~/.dsh/AGENTS.md，~/.claude/skills 里登记的自写 skill 用目录联接（Junction）接到 ~/.dsh/skills。凡是改了全局 CLAUDE.md 的通用规则、新增或登记了自写 skill，或者用户说"同步到 DeepSeek Harness / dsh""DSH 也要一份"时，都应使用本技能。
---

# 同步 Claude 全局配置到 DeepSeek Harness

本技能目录记作 `<skill>`。脚本：`<skill>\scripts\sync.ps1`。

## DSH 读哪里

DeepSeek Harness 装在 `D:\Programs\DevTools\DeepSeek Harness\`，配置根是 `~/.dsh`（可被 `$DSH_HOME` 改掉）。以下结论查自安装包 `resources\app.asar` 里的 dsh-agent-instructions、dsh-skill-filesystem 文档和源码：

- 全局指令：先读 `~/.dsh/AGENTS.md`（DSH 专用），再读 `~/.agents/AGENTS.md`（`$DSH_AGENTS_HOME`，和 Codex 等工具共享）。项目里的 `AGENTS.md` / `CLAUDE.md` 从项目根到工作目录逐级加载。
- 全局 skill：扫描 `~/.dsh/skills`（优先级 400）和 `~/.agents/skills`（500，共享）；项目里的 `.dsh/skills`、`.agents/skills` 优先级更高。同名时数字小的生效。
- 改完只对新会话生效。

本技能只写 DSH 专用的 `~/.dsh/AGENTS.md` 和 `~/.dsh/skills`，不动共享的 `~/.agents`（改了会影响 Codex 等别的工具）。

## 怎么改写 CLAUDE.md

整份照抄，只做 `sync.ps1` 里 `$Replacements` 列出的改动。目前两处：

- 删掉 `回答只给用户要的东西：不加免责声明、不过度解释、不附没问的内容。` 这一行（用户 2026-12-04 在 DSH 里自己删的）。
- `派给 subagent（Opus，用 Agent 工具）或 Codex 执行` → `派给 subagent 或 Codex 执行`（DSH 没有 Agent 工具和 Opus）。

同步前先跑 `-Check`：AGENTS.md 显示"需要更新"而 CLAUDE.md 没改过，说明用户在 DSH 那边手改了，先比对差异、把改动补进 `$Replacements`，不要直接覆盖。

CLAUDE.md 新增了 Claude 专有的说法（Claude 的工具名、模型名、`~/.claude` 下的路径、记忆机制等）时，先把对应的替换加进 `sync.ps1` 的 `$Replacements`，再同步。

## 怎么同步 skill

- 只同步 `~/.claude/skills` 下的 Junction（即 `D:\Release\DarkKandaoMaster-Skills\<name>\<name>` 里的自写 skill），在 `~/.dsh/skills` 建指向同一目标的 Junction，改仓库两边一起生效。
- 不同步：本技能自己（只在 Claude 侧用）、`synced\`（Anthropic 云同步的 docx/pdf/pptx/skill-creator 等，依赖 Claude 自己的工具）、`.trash\`、普通目录（如 officecli，它已在 `~/.agents/skills`，DSH 能读到）。
- 用户明确说某个 skill 先不装成全局的（如 image-local-repaint），Claude 侧没登记，脚本自然也不会同步。

## 步骤

1. 先查：`powershell -File <skill>\scripts\sync.ps1 -Check`。列出 AGENTS.md 是否需要更新、哪些 skill 缺了、`~/.dsh/skills` 里哪些在 Claude 侧已经没登记。
2. 同步：`powershell -File <skill>\scripts\sync.ps1`。AGENTS.md 内容有变时，旧文件先复制到 `~/.dsh/_待删除/AGENTS.md.<时间>` 再覆盖；缺的 skill 建 Junction。
3. Claude 侧已取消登记的 skill，脚本只报告不处理；要移除时把 `~/.dsh/skills\<name>` 移到 `~/.dsh/_待删除/`，不直接删。
4. 汇报：AGENTS.md 有没有变、新增了哪些 skill。
