# Agent Work Standards

A project workflow for coding agents such as Antigravity, Claude Code, Codex, Gemini CLI, and Cursor. Resolve trade-offs in this order: prevent damage, preserve rollback, minimize changes, keep changes traceable, then optimize for speed.

- [Standing rules](rules/agent-work-standards.md) define when to load the skill and which requirements apply to every task.
- [The skill](SKILL.md) covers planning, verification, review, and delivery. It links to task-specific references for resources, system changes, delegation, external projects, visual and UI design, chat archives, and technical teaching.
- [The optional resource registry](templates/reuseresource/README.md) tracks downloaded dependencies, models, generated images, and local services so agents can reuse them.

## Repository layout

```text
agent-work-standards/
├── SKILL.md
├── scripts/
│   └── check-resources.ps1
├── references/
│   ├── external-projects.md
│   ├── resource-registry.md
│   ├── review-and-subagents.md
│   ├── system-environment.md
│   ├── ui-verification.md
│   ├── chat-archive.md
│   └── teaching.md
├── rules/
│   └── agent-work-standards.md
└── templates/
    └── reuseresource/
        ├── README.md
        ├── _template.md
        └── _service-template.md
```

## Install

### CC Switch

1. Add this repository as a skill source in CC Switch and choose the target tools.
2. Add `rules/agent-work-standards.md` to the global Prompts or Rules and distribute it to the same tools.

### Skills CLI

```bash
npx skills add linuxlemon256/agent-work-standards
```

Then install the standing rules using the relevant location below.

### Manual installation

Copy `SKILL.md`, `scripts/`, and `references/` into the skill directory for your tool. Install the standing rules separately.

| Tool | Skill directory | Standing rules |
|---|---|---|
| Antigravity | `~/.gemini/config/skills/agent-work-standards/` | Copy to `~/.gemini/config/rules/agent-work-standards.md` |
| Claude Code | `~/.claude/skills/agent-work-standards/` | Append to `~/.claude/CLAUDE.md` |
| Codex | `~/.codex/skills/agent-work-standards/` | Append to `~/.codex/AGENTS.md` |
| Gemini CLI | Use the skill directory configured for your installation | Append to `~/.gemini/GEMINI.md` |
| Cursor or Windsurf | Use the skill directory configured for your installation | Paste into global User Rules |
| Single project | `<project>/.agents/skills/agent-work-standards/` | Follow the tool's project rule configuration |

## Optional resource registry

The skill includes `scripts/check-resources.ps1`. You can run it without a registry. The available local checks still run, and the skill directs the agent to inspect local caches, ports, and processes where relevant.

To initialize the registry from this checkout without overwriting existing entries:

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

The checker reads both English fields and legacy Chinese fields. The registry contains local paths and asset records. Keep it out of public repositories.

## Writing rules for maintainers

Keep the standards executable rather than aspirational.

- Every hard rule states its exception, boundary, or a counterexample. A rule with no stated boundary gets waived by whoever finds it inconvenient first.
- Keep the review-exemption trigger words bilingual and exact: `绝对信任`, `坚决执行`, `ABSOLUTE TRUST`, `EXECUTE WITHOUT REVIEW`. A message that mixes a trigger with another instruction is not an exemption.
- Body text stays English for consistent terminology across models; user-facing prompts and trigger words keep their original Chinese where the user speaks Chinese.
- When a rule grows past one screen, move the detail into `references/` and leave one pointer line here.

## Uninstall

- In CC Switch, deselect or remove the skill and its standing rules.
- For a manual installation, remove the installed `skills/agent-work-standards/` directory and the rule file or section you added.

## License

[MIT](./LICENSE)
