# dsh-config-sync 技能：用户须知

这份文档写给使用者本人看。技能本身的说明见 `dsh-config-sync/SKILL.md`。

## 它做什么

把 Claude Code 的全局配置同步一份给 DeepSeek Harness（DSH）：

- `~/.claude/CLAUDE.md` 复制成 `~/.dsh/AGENTS.md`，只做脚本里列出的改动（目前是：删掉"回答只给用户要的东西…"那行，"subagent（Opus，用 Agent 工具）"改成"subagent"）。
- `~/.claude/skills` 里登记的自写 skill，在 `~/.dsh/skills` 建目录联接，指向同一个仓库目录，改一处两边都生效。

不动共享的 `~/.agents`（Codex 等工具也读它）。Anthropic 云同步的 skill 不同步。

## 怎么叫它

改了全局 CLAUDE.md 或新登记了 skill 之后说一句"同步到 DSH"就行。也可以自己跑：

```powershell
powershell -File dsh-config-sync\scripts\sync.ps1 -Check   # 只查不改
powershell -File dsh-config-sync\scripts\sync.ps1          # 同步
```

## 注意

- 同步只对新开的 DSH 会话生效。
- AGENTS.md 会被整份覆盖，旧的先备份到 `~/.dsh/_待删除/`。直接在 DSH 那边改了 AGENTS.md 也没关系，同步前我会先比对，把你的改动补进脚本的替换规则再同步。
