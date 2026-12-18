<h1 align="center">Agent Work Standards</h1>

<p align="center">
  <strong>A structured, cross-tool engineering workflow for AI coding agents.</strong>
</p>

<p align="center">
  <a href="https://github.com/linuxlemon256/agent-work-standards/releases"><img src="https://img.shields.io/github/v/release/linuxlemon256/agent-work-standards?display_name=tag&style=flat-square&color=38BDF8" alt="Release" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-34D399?style=flat-square" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/tools-Antigravity%20%7C%20Claude%20%7C%20Codex%20%7C%20Gemini%20%7C%20Cursor-818CF8?style=flat-square" alt="Supported Tools" />
  <img src="https://img.shields.io/badge/platforms-Windows%20%7C%20macOS%20%7C%20Linux-0EA5E9?style=flat-square" alt="Cross-Platform" />
</p>

<p align="center">
  <strong>English</strong> · <a href="./README.zh-CN.md">简体中文</a>
</p>

---

## Overview

**Agent Work Standards** provides an executable, token-efficient engineering workflow for AI coding agents (**Antigravity, Claude Code, Codex, Gemini CLI, Cursor, and Windsurf**). All trade-offs are resolved in a fixed priority order:

> **Prevent damage > Preserve rollback > Minimize changes > Keep changes traceable > Optimize for speed**

```mermaid
flowchart LR
    L1["Layer 1: Standing Rules (~24 lines, always on)"]
    L2["Layer 2: SKILL.md + 7 Reference Modules (on-demand)"]
    L3["Layer 3: ~/.reuseresource/ + check-resources.ps1 (optional)"]

    L1 -- "Triggers before risky work" --> L2
    L2 -- "Reuses local assets & ports" --> L3
```

### Why This 3-Layer Architecture?

1. **Lightweight Standing Rules (`rules/agent-work-standards.md`)** — Always loaded (~24 lines). Enforces non-negotiable safety boundaries, mandatory `~/.reuseresource/` read/write gates, and triggers loading the full skill before risky work.
2. **On-Demand Skill & References (`SKILL.md` + `references/`)** — Loaded only when needed. Keeps routine chat cheap while supplying detailed procedures for planning, testing, rollback, delivery, visual design, external project vetting, and technical coaching.
3. **Optional Local Resource Registry (`templates/reuseresource/` + `scripts/check-resources.ps1`)** — Tracks local packages, models, generated images, services, and verified issue fixes so agents reuse local assets instead of redownloading or colliding on ports.

---

## Quick Start

### Prerequisites & Platform Support

- **Markdown workflow (`SKILL.md`, `rules/`, `references/`)**: Cross-platform (Windows, macOS, Linux) across any agent supporting rules/skills.
- **Automated checker (`scripts/check-resources.ps1`)**: Windows PowerShell 5.1+ / PowerShell 7+. On macOS/Linux (or when PowerShell is unavailable), the skill automatically falls back to manual checks (`ss -lntp`, `ps aux`, and inspecting `~/.reuseresource/`).

### Option 1: CC Switch (Recommended for Multi-Tool Setups)

1. Add `https://github.com/linuxlemon256/agent-work-standards` as a Skill source in CC Switch and enable it for your target tools.
2. Add the contents of `rules/agent-work-standards.md` to CC Switch global Prompts / Rules and sync to the same tools.

### Option 2: Skills CLI

```bash
npx skills add linuxlemon256/agent-work-standards
```

Then install `rules/agent-work-standards.md` using the manual table below.

### Option 3: Manual Installation

<details>
<summary><strong>Copy locations for Antigravity, Claude Code, Codex, Gemini CLI, Cursor &amp; Windsurf</strong></summary>

Copy `SKILL.md`, `scripts/`, and `references/` into your tool's `skills/agent-work-standards/` directory, then install `rules/agent-work-standards.md`:

| Tool | Skill Directory | Standing Rules Location |
| :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/skills/agent-work-standards/` | Copy to `~/.gemini/config/rules/agent-work-standards.md` |
| **Claude Code** | `~/.claude/skills/agent-work-standards/` | Append to `~/.claude/CLAUDE.md` |
| **Codex** | `~/.codex/skills/agent-work-standards/` | Append to `~/.codex/AGENTS.md` |
| **Gemini CLI** | Configured Gemini skills directory | Append to `~/.gemini/GEMINI.md` |
| **Cursor / Windsurf** | Configured IDE skills directory | Paste into global User Rules |
| **Single Project** | `<project>/.agents/skills/agent-work-standards/` | Add to project `AGENTS.md` / rules |

</details>

### Optional: Initialize Local Resource Registry (`~/.reuseresource/`)

The workflow runs cleanly even without `~/.reuseresource/` (falling back to live cache/port/process checks).

<details>
<summary><strong>Initialize templates on Windows PowerShell (non-destructive)</strong></summary>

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

The checker supports both English and legacy Chinese registry field names. **Never commit `~/.reuseresource/` to a public repository**, as it stores local machine paths and asset metadata.

</details>

---

## Reference Modules (7)

| Module | Triggered When | Key Coverage |
| :--- | :--- | :--- |
| [resource-registry.md](references/resource-registry.md) | Installing packages, downloading models/files, starting/stopping services, generating images, or troubleshooting | Integrity-verified reuse, 6-field service records, 7-field model records, auto-detected `issues/` logging |
| [system-environment.md](references/system-environment.md) | Changing host environment, PATH, Registry, or startup | Single installation root, single startup entry, high-impact `system-changes/` filings, exact uninstall commands |
| [review-and-subagents.md](references/review-and-subagents.md) | Multi-file changes, written deliverables, parallel delegation, or speed-critical swarm mode | Read-only pre-delivery review, depth-2 swarm parallelism with peer sync, non-overlapping write scopes, model ownership |
| [external-projects.md](references/external-projects.md) | Given an external repo, archive, or docs URL | Read-only default review, exact bilingual exemption triggers, confirmation handshake, `restore.ps1` |
| [ui-verification.md](references/ui-verification.md) | Designing or changing any visual output or UI | Direction first, responsive/static visual checks, anti-default aesthetic constraints |
| [chat-archive.md](references/chat-archive.md) | User explicitly asks to back up or export a conversation | Structured export into `~/.chat-archive/` without polluting project roots |
| [teaching.md](references/teaching.md) | User asks for technical teaching, study plan, or learning code review/testing | Goal & technical diagnostic, 4-stage syllabus (Fundamentals → Advanced → Resilience → Firefighting), no code/verbal patches, proactive pacing |

---

## Core Mechanisms

- **Pre-Action Gate**: Non-exempt tasks (file edits, installs, downloads, service starts, image generation, troubleshooting, system changes, external repos) load `SKILL.md` first. Multi-file tasks (2+ target files) require a written plan before the first write.
- **Mandatory Registry Read/Write (`~/.reuseresource/`)**: Checks `~/.reuseresource/` (including `issues/` before troubleshooting) and live ports/processes before acting, and registers newly created/used reusable assets, services, and verified fixes before delivery.
- **Explicit Chat Archives (`~/.chat-archive/`)**: Only written when the user explicitly requests a conversation backup or export.
- **Tool-Level Guard (`gate-guard`)**: On hosts running the optional `gate-guard` plugin (e.g., `dsh-tui`), install/download commands require a fresh timestamp from `check-resources.ps1 -WriteStamp` (within 15 minutes). Disable host-wide by setting `DSH_GATE_GUARD_OFF=1` and restarting the host process.
- **Pre-Push Hygiene**: Before pushing to a remote repository, verifies `README.md` accuracy/redaction and checks whether Git tags or GitHub Releases need to be updated.

---

## Repository Layout

```text
agent-work-standards/
├── SKILL.md                             # Core workflow and reference router (on-demand)
├── rules/
│   └── agent-work-standards.md          # Lightweight always-on standing rules (~24 lines)
├── scripts/
│   └── check-resources.ps1              # Pre-action checker for issues, assets, and ports (PowerShell)
├── references/
│   ├── resource-registry.md             # Local service reuse, asset/model/image registration & issues/
│   ├── system-environment.md            # Machine-level installation roots, startup & clean uninstall
│   ├── review-and-subagents.md          # Pre-delivery review, subagent delegation & model ownership
│   ├── external-projects.md             # External vetting, exact exemption triggers & recovery points
│   ├── ui-verification.md               # Visual & UI design verification constraints
│   ├── chat-archive.md                  # Explicit conversation backup to ~/.chat-archive/
│   └── teaching.md                      # Technical coaching & 4-stage syllabus
├── templates/reuseresource/             # Optional initial templates for ~/.reuseresource/
├── README.md / README.zh-CN.md          # Bilingual documentation
└── LICENSE                              # MIT License
```

---

## Verification & FAQ

### Quick Verification

1. **Test the checker script (Windows PowerShell)**:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\check-resources.ps1" -Name sample-check
   ```
   A valid run exits with code `0` and prints a final `Result: …` (or `结论: …`) summary line.
2. **Test rule activation**: Open a new agent session and ask it to modify two files or install a dependency. Confirm it reads `SKILL.md`, checks resources/ports, and presents a plan before writing.

### FAQ

- **What if `~/.reuseresource/` does not exist?** Nothing breaks. The script and skill skip registry lookups, fall back to live cache/port/process checks, and note that the registry is unavailable.
- **Why does `check-resources.ps1` not write `.gate-stamp` by default?** To keep routine checks strictly read-only. Pass `-WriteStamp` when integrating with `gate-guard`.

---

## Updating & Uninstall

- **Update**: Click **Update** in CC Switch (and re-sync `rules/agent-work-standards.md`), re-run `npx skills add linuxlemon256/agent-work-standards`, or pull `main` / download from [GitHub Releases](https://github.com/linuxlemon256/agent-work-standards/releases).
- **Uninstall**: Deselect/remove the skill and global rule in CC Switch, or delete `skills/agent-work-standards/` and `rules/agent-work-standards.md` manually.

## Maintainer Guidelines

Keep standards executable rather than aspirational:

- Every hard rule must state its boundary, exception, or counterexample. Unbounded rules get silently ignored.
- Keep review-exemption trigger phrases bilingual and exact: `绝对信任`, `坚决执行`, `ABSOLUTE TRUST`, `EXECUTE WITHOUT REVIEW`. A message mixing a trigger with other instructions is not an exemption.
- Keep body text in English for consistent cross-model terminology; preserve original Chinese user-facing phrases and triggers where applicable.
- Keep `SKILL.md` concise; move detailed procedures over one screen into `references/` with a single router entry.
- Verify `README.md` accuracy and check tag/release alignment before pushing milestone changes.

## License

Licensed under the [MIT License](./LICENSE).
