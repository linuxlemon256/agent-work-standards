# Agent Work Standards（通用工程作业规程）

一套面向 AI 编程代理（Antigravity、Claude Code、Codex、Gemini CLI、Cursor 等）的通用作业规程，核心原则为：

> **不破坏 > 可回滚 > 最小改动 > 可追溯 > 效率**

采用 **「轻 Rule（常驻守门）+ 重 Skill（按需展开）+ 可选资源登记表」** 分层设计：
- **常驻 Rule（17 行）**：极低 token 占用，守住核心红线并强制在动手前触发读取完整规程；
- **完整 Skill（`SKILL.md` + `scripts/` + `references/`）**：按需加载的详细 SOP、三道闸检查脚本、资源与服务复用、环境隔离细则、子代理复核规范、外部项目审查与交付自检清单；
- **可选资源登记表模板（`templates/reuseresource/`）**：用于本机复用已下载的依赖、模型、生成图与本地服务，避免重复下载与端口冲突。

---

## 目录结构

```text
agent-work-standards/
├── SKILL.md                             # 主规程（按需加载）
├── scripts/
│   └── check-resources.ps1              # 三道闸一键检查脚本（装完 Skill 即用）
├── references/
│   ├── resource-registry.md             # 本机服务探测与资源/模型/图片登记细则
│   ├── system-environment.md            # 系统与环境、开机自启、卸载细则
│   ├── review-and-subagents.md          # 子代理编排与内容型产出复核细则
│   └── external-projects.md             # 外部项目审查、授权与复原点细则
├── rules/
│   └── agent-work-standards.md          # 17 行跨工具通用常驻守门 Rule
├── templates/
│   └── reuseresource/                   # 可选：~/.reuseresource/ 初始空模板
│       ├── README.md
│       ├── _template.md
│       └── _service-template.md
└── README.md
```

---

## 安装与接入

### 方式一：使用 CC Switch（推荐多工具用户）
1. 在 CC Switch 中添加本仓库作为 Skill 源，勾选需要下发的目标工具（Antigravity / Claude Code / Codex / Gemini CLI 等）；
2. 将 `rules/agent-work-standards.md` 的内容添加到 CC Switch 的全局 Prompts / Rules 中同步分发。

### 方式二：使用 Skills CLI（通用一键安装）
```bash
npx skills add linuxlemon256/agent-work-standards
```
然后按下方手动步骤配置常驻守门 Rule。

### 方式三：手动复制到各工具目录

1. **安装 Skill**：将根目录 `SKILL.md`、`scripts/` 和 `references/` 复制到对应工具的 `skills/agent-work-standards/`：
   - Antigravity：`~/.gemini/config/skills/agent-work-standards/`
   - Claude Code：`~/.claude/skills/agent-work-standards/`
   - Codex：`~/.codex/skills/agent-work-standards/`
   - 单项目通用：`<project>/.agents/skills/agent-work-standards/`
2. **安装常驻守门 Rule**：将 `rules/agent-work-standards.md` 放入对应全局规则位置：
   - Antigravity：`~/.gemini/config/rules/agent-work-standards.md`
   - Claude Code：追加至 `~/.claude/CLAUDE.md`
   - Codex：追加至 `~/.codex/AGENTS.md`
   - Gemini CLI：追加至 `~/.gemini/GEMINI.md`
   - Cursor / Windsurf：粘贴至全局 `User Rules`

---

## 可选：初始化本机资源登记表（`~/.reuseresource/`）

规程自带 `scripts/check-resources.ps1`，装完 Skill 即可直接运行三道闸（若尚未初始化 `~/.reuseresource/`，脚本与代理会自动降级为检查本机缓存、端口与进程，不会卡死）。

如需启用完整登记表（PowerShell）：
```powershell
New-Item -ItemType Directory -Force "$HOME\.reuseresource" | Out-Null
Copy-Item ".\templates\reuseresource\*" "$HOME\.reuseresource\" -Force
```

> **提示**：`~/.reuseresource/` 存放的是你本机的路径与资产记录，**切勿提交到公开仓库**。

---

## 卸载与回滚

- 通过 CC Switch 安装：在 CC Switch 中取消勾选或移除该 Skill 与对应 Prompt；
- 手动安装：删除上述 `skills/agent-work-standards/` 目录与全局规则中的对应文件/段落即可。

---

## License

[MIT](./LICENSE)
