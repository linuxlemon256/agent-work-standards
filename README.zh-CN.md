<h1 align="center">Agent Work Standards</h1>

<p align="center">
  <strong>面向 AI 编程智能体的跨工具标准化工程作业规程。</strong>
</p>

<p align="center">
  <a href="https://github.com/linuxlemon256/agent-work-standards/releases"><img src="https://img.shields.io/github/v/release/linuxlemon256/agent-work-standards?display_name=tag&style=flat-square&color=38BDF8" alt="Release" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-34D399?style=flat-square" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/tools-Antigravity%20%7C%20Claude%20%7C%20Codex%20%7C%20Gemini%20%7C%20Cursor-818CF8?style=flat-square" alt="Supported Tools" />
  <img src="https://img.shields.io/badge/platforms-Windows%20%7C%20macOS%20%7C%20Linux-0EA5E9?style=flat-square" alt="Cross-Platform" />
</p>

<p align="center">
  <a href="./README.md">English</a> · <strong>简体中文</strong>
</p>

---

## 项目简介

**Agent Work Standards** 是一套可执行、低上下文开销的跨工具 AI 编程作业规程，适用于 **Antigravity、Claude Code、Codex、Gemini CLI、Cursor 与 Windsurf**。所有工程权衡均遵循固定优先级：

> **不破坏 > 可回滚 > 最小改动 > 可追溯 > 效率**

```mermaid
flowchart LR
    L1["第一层：常驻精简规则（~18 行，始终生效）"]
    L2["第二层：SKILL.md + 10 个扁平参考模块（按需并行加载）"]
    L3["第三层：~/.reuseresource/ + check-resources.ps1（可选登记表）"]

    L1 -- "高风险任务触发加载" --> L2
    L2 -- "复用本机依赖、模型与端口" --> L3
```

### 为什么采用三层架构？

1. **轻量常驻规则（`rules/agent-work-standards.md`）**：始终加载（约 18 行），负责守住不可妥协的安全底线、`~/.reuseresource/` 读写硬闸、开工体量评估，并要求工程任务必读 `SKILL.md` 且并行加载命中的专项模块。
2. **按需加载技能与参考手册（`SKILL.md` + `references/`）**：仅在需要时读取，避免日常对话浪费 Token，同时为规划、测试、回滚、交付、UI 视觉验收、外部项目审查与技术教学提供详细 SOP。
3. **可选本机资源登记表（`templates/reuseresource/` + `scripts/check-resources.ps1`）**：记录本机依赖包、模型、生成图片、常驻服务端口与已验证排错经验（`issues/`），防止重复下载与端口冲突。

---

## 快速上手

### 环境与平台支持

- **跨平台 Markdown 规程（`SKILL.md`、`rules/`、`references/`）**：支持 Windows、macOS、Linux 下所有具备 Rules / Skills 机制的 AI 工具。
- **自动化检查脚本（`scripts/check-resources.ps1`）**：面向 Windows PowerShell 5.1+ / PowerShell 7+；在 macOS/Linux 或无 PowerShell 环境下，Skill 会自动降级为手工检查（`ss -lntp`、`ps aux` 及直接查看 `~/.reuseresource/`）。

### 方式一：CC Switch（多工具推荐）

1. 在 CC Switch 中将 `https://github.com/linuxlemon256/agent-work-standards` 添加为 Skill 源，并启用到你的目标工具。
2. 将 `rules/agent-work-standards.md` 内容添加到 CC Switch 全局 Prompts / Rules，同步到相同的工具。

### 方式二：Skills CLI

```bash
npx skills add linuxlemon256/agent-work-standards
```

随后按下方手动安装表同步常驻规则 `rules/agent-work-standards.md`。

### 方式三：手动安装

<details>
<summary><strong>Antigravity / Claude Code / Codex / Gemini CLI / Cursor / Windsurf 安装路径对照表</strong></summary>

将 `SKILL.md`、`scripts/`、`references/` 复制到对应工具的 `skills/agent-work-standards/` 目录，并配置 `rules/agent-work-standards.md`：

| 工具 | Skill 目录 | 常驻规则位置 |
| :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/skills/agent-work-standards/` | 复制到 `~/.gemini/config/rules/agent-work-standards.md` |
| **Claude Code** | `~/.claude/skills/agent-work-standards/` | 追加到 `~/.claude/CLAUDE.md` |
| **Codex** | `~/.codex/skills/agent-work-standards/` | 追加到 `~/.codex/AGENTS.md` |
| **Gemini CLI** | 已配置的 Gemini skills 目录 | 追加到 `~/.gemini/GEMINI.md` |
| **Cursor / Windsurf** | IDE 对应的 skills 目录 | 粘贴到全局 User Rules |
| **单项目生效** | `<project>/.agents/skills/agent-work-standards/` | 写入项目 `AGENTS.md` / 规则文件 |

</details>

### 可选：初始化本机资源登记表（`~/.reuseresource/`）

即使不建 `~/.reuseresource/`，整套流程也能正常运行（自动降级为实时查缓存、端口与进程）。

<details>
<summary><strong>Windows PowerShell 无损初始化模板命令</strong></summary>

```powershell
$registry = Join-Path $HOME '.reuseresource'
New-Item -ItemType Directory -Force -Path $registry | Out-Null
Get-ChildItem -LiteralPath '.\templates\reuseresource' -File | ForEach-Object {
    $destination = Join-Path $registry $_.Name
    if (-not (Test-Path -LiteralPath $destination)) {
        Copy-Item -LiteralPath $_.FullName -Destination $destination
    }
}
```

检查脚本同时兼容英文与旧版中文登记字段。**切勿将 `~/.reuseresource/` 提交到公开仓库**，其中包含本机绝对路径与资产元数据。

</details>

---

## 10 个参考模块

| 模块 | 触发场景 | 核心覆盖内容 |
| :--- | :--- | :--- |
| [resource-registry.md](references/resource-registry.md) | 装包、下模型/文件、启停服务、生图、排错或 `gate-guard` | 完整性校验复用、6 字段服务登记、7 字段模型登记、`issues/` 故障经验库、`gate-guard` |
| [planning-and-testing.md](references/planning-and-testing.md) | 增删改 2 个及以上目标文件，或进入多轮测试排错循环 | 写前计划、5 轮测试循环、连续失败根因校验、轮次报告 |
| [swarm-mode.md](references/swarm-mode.md) | 大任务自动触发，或用户要求提速 / 蜂群模式 | 深度 2 最大并发、父↔深度 1 与同级互信沟通、写入范围互斥 |
| [review-and-subagents.md](references/review-and-subagents.md) | 交付前复核（多文件或内容型交付物）、常规委派或模型所有权 | 交付前只读复核、长任务整包外派、模型分级修改权限 |
| [system-environment.md](references/system-environment.md) | 修改系统环境、PATH、注册表或开机自启 | 单一安装根、单一自启入口、`system-changes/` 重大系统变更备案、精确卸载命令 |
| [git-and-release.md](references/git-and-release.md) | 向远端推送（`git push`）或管理 Tag / Release | 推送前标杆 README 核验、Tag 与 GitHub Release 同步检查 |
| [external-projects.md](references/external-projects.md) | 收到外部仓库、压缩包或文档链接 | 默认只读审查、中英精确免审触发词、握手确认与 `restore.ps1` 复原点 |
| [ui-verification.md](references/ui-verification.md) | 设计或修改任何视觉产物与前端 UI | 视觉方向先行、静态与响应式校验、去模板化审美约束 |
| [chat-archive.md](references/chat-archive.md) | 用户明确要求备份或导出对话记录 | 结构化导出至 `~/.chat-archive/`，不污染项目根 |
| [teaching.md](references/teaching.md) | 用户要求技术教学、学习计划或教学式代码审查/测试 | 目标与技术摸底、四阶段大纲（基础 → 进阶 → 韧性 → 救火）、不代写代码与口头补丁、主动控节奏 |

---

## 核心内置机制

- **动手前硬闸**：非豁免任务（改文件、安装、下载、启服务、生图、排错、改系统环境、处理外部项目）必须先加载 `SKILL.md`；涉及 2 个及以上目标文件的任务，动笔前必须先给书面计划。
- **登记表必读必写（`~/.reuseresource/`）**：装/下/跑前必查登记表（排错先查 `issues/`）与实时端口/进程；新构建、下载或验证通过的可复用资产与故障解法必须在交付前补登记。
- **显式对话归档（`~/.chat-archive/`）**：仅在用户明确要求备份或导出对话时写入。
- **工具级门禁（`gate-guard`）**：在启用可选 `gate-guard` 插件的宿主（如 `dsh-tui`）上，安装/下载命令要求 `check-resources.ps1 -WriteStamp` 写入的 15 分钟内新鲜时间戳；如需全局关闭，设置 `DSH_GATE_GUARD_OFF=1` 并重启宿主进程。
- **推送前卫生检查**：向远端仓库推送前核对 `README.md` 准确性与脱敏状态，并确认是否需要同步打 Git Tag 或发布 GitHub Release。

---

## 仓库目录结构

```text
agent-work-standards/
├── SKILL.md                             # 精简工程基线与扁平多标签路由（按需加载）
├── rules/
│   └── agent-work-standards.md          # 轻量常驻规则（约 18 行）
├── scripts/
│   └── check-resources.ps1              # 故障库、资产与端口前置检查脚本（PowerShell）
├── references/
│   ├── resource-registry.md             # 本地服务复用、资产/模型/图片登记、issues/ 与 gate-guard
│   ├── planning-and-testing.md          # 写前计划、5 轮测试循环与轮次报告
│   ├── swarm-mode.md                    # 开工体量评估、深度 2 蜂群并发与同级互通
│   ├── review-and-subagents.md          # 交付前复核、常规子代理委派与模型所有权
│   ├── system-environment.md            # 机器级安装根、开机自启与 system-changes/ 备案
│   ├── git-and-release.md               # 推送前 README 标杆核验与 Release 同步
│   ├── external-projects.md             # 外部项目审查、免审触发词与复原点
│   ├── ui-verification.md               # 视觉与 UI 设计验收约束
│   ├── chat-archive.md                  # 显式对话备份至 ~/.chat-archive/
│   └── teaching.md                      # 技术教学与四阶段大纲
├── templates/reuseresource/             # ~/.reuseresource/ 可选初始化模板
├── tests/routing-cases.md               # 维护者路由回归测试用例（运行时不加载）
├── README.md / README.zh-CN.md          # 中英文双语文档
└── LICENSE                              # MIT 开源协议
```

---

## 安装验证与 FAQ

### 快速验证

1. **测试检查脚本（Windows PowerShell）**：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\check-resources.ps1" -Name sample-check
   ```
   正常运行时退出码为 `0`，并输出 `Result: …`（或 `结论: …`）总结行。
2. **测试规则生效**：新开一个 Agent 对话，让它修改两个文件或安装依赖，确认它会先读取 `SKILL.md`、检查本机资源/端口，并在动手前给出书面计划。

### 常见问题

- **没有 `~/.reuseresource/` 怎么办？** 完全不影响运行。脚本与 Skill 会自动跳过登记表查询，降级为实时查缓存、端口与进程，并提示登记表不可用。
- **为什么 `check-resources.ps1` 默认不写 `.gate-stamp`？** 为保证常规检查严格只读；仅在对接 `gate-guard` 时传 `-WriteStamp`。

---

## 更新与卸载

- **更新**：在 CC Switch 中点击更新（并同步 `rules/agent-work-standards.md`），或重跑 `npx skills add linuxlemon256/agent-work-standards`，或拉取 `main` / 从 [GitHub Releases](https://github.com/linuxlemon256/agent-work-standards/releases) 下载。
- **卸载**：在 CC Switch 中取消勾选/移除 Skill 与全局规则；手动安装则删除 `skills/agent-work-standards/` 与 `rules/agent-work-standards.md` 即可。

## 维护者约定

保持规程「可执行」而非口号化：

- 每条硬规则都必须写明边界、例外或反例，无边界的规则容易在实践中被静默绕过。
- 免审触发词保持中英双语且精确匹配：`绝对信任`、`坚决执行`、`ABSOLUTE TRUST`、`EXECUTE WITHOUT REVIEW`（混杂其他指令的消息不触发免审）。
- 规程正文统一使用英文以保持跨模型术语一致，面向用户的中文提示与触发词保留原文。
- 保持 `SKILL.md` 精炼，超过一屏的细则统一拆入 `references/` 并只留一行路由指针。
- 推送重要版本前核验 `README.md` 准确性并检查 Tag / Release 是否同步。

## 开源协议

基于 [MIT License](./LICENSE) 开源。
