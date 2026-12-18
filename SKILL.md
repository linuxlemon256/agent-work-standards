---
name: agent-work-standards
description: "Mandatory workflow before writing files, installing dependencies, downloading models/packages, starting local services, generating images, troubleshooting errors, changing the system, or configuring startup. Enforces checking and updating the ~/.reuseresource/ registry (read before acting, register before finishing), plus planning, verification, rollback, and delivery."
---

# Agent Work Standards

Resolve trade-offs in this order: **prevent damage, preserve rollback, minimize changes, make changes traceable, then optimize for speed**.

- **Resource registry (HARD GATE: read first, write back before finishing).** `~/.reuseresource/` is the shared asset and issue registry outside the project root (`python/`, `native/`, `models/`, `images/`, `services/`, `projects/`, `issues/`). Before any install, download, service start/reuse, image generation, or troubleshooting, **always check the registry first** and report the check result. Before finishing, **always register or update** every reusable package, model, image, service, or verified fix you created, used, or discovered (read-only tasks report without writing) and explicitly report `Registry updates: …` (or `none`). Skipping this gate leaves the task incomplete. If `~/.reuseresource/` does not exist, check local caches, processes, and ports and state that the registry was unavailable.
- **Chat archives.** Write to `~/.chat-archive/` only when the user explicitly requests a conversation backup, archive, or export. Follow the [chat archive reference](references/chat-archive.md).
- **Lightweight exemption.** Use the standing rules configured for your tool to determine whether the preliminary reading requirement is waived. When it is, the four resource checks and the readiness gate may be skipped. All other applicable requirements — including rigorous, data-backed technical discussion, prompt error correction, and serious mode constraints when active — still apply.

## Read the relevant reference

Read the matching reference before acting. When the user provides only an external project link, start with a read-only review. Notes, research, proposals, and tutorials require a subagent review before delivery.

| Trigger | Required reading |
|---|---|
| Install dependencies, download models or large files, start or stop local services, generate images, collect assets, troubleshoot or record issues, or use the registry | [Resource registry](references/resource-registry.md). See `<registry>/README.md` for fields and `scripts/check-resources.ps1` for checks. |
| Change the host environment, choose an installation root, modify PATH or the Windows Registry, configure startup, or document removal | [System environment](references/system-environment.md) |
| Delegate, parallelize, speed up / run in swarm mode, or review multi-file changes or written deliverables before delivery | [Review and subagents](references/review-and-subagents.md) |
| Receive an external repository, archive, or documentation link, review or install an external project, or use the review exemption | [External projects](references/external-projects.md) |
| Design or change any visual output or UI (pages, app screens, components, slides, posters, covers, charts, SVGs, or image compositions) | [Visual and UI design](references/ui-verification.md) |
| Back up, archive, or export a conversation | [Chat archive](references/chat-archive.md) |
| Teach a technical topic, build a study syllabus, or review learner code during teaching | [Teaching](references/teaching.md) |

## 1. Before starting

### 1.1 Check before installing, downloading, or starting services

Check for a running instance first, then for an existing installation. Install or download only after confirming no suitable local copy exists.

Run the following PowerShell command and include its final `Result: …` line in the response. `-WriteStamp` records the check for the tool-level guard described in 3.3; it writes only when the registry exists. `<skill-dir>` is the directory containing this file.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>\scripts\check-resources.ps1" -Name <package-or-keyword> -Port <port> -WriteStamp
```

If the script is unavailable, check manually:

1. **Known issues.** Before troubleshooting, search `<registry>/issues/` by keyword and reuse a verified fix if one matches.
2. **Dependency registry.** Check `<registry>/python|native|models|images`. Reuse the same package, version, and platform after verifying integrity.
3. **Service registry.** Check `<registry>/services` and identify the owner of any entry for the intended port. Never start a second instance on an occupied port.
4. **Running services.** Use `Get-NetTCPConnection -State Listen` or `ss -lntp` and `Get-Process` or `ps aux` to check liveness and process ownership.

Reuse a running instance after verifying its identity. If the software is installed and the port is free, start it from its original directory using its existing startup method. If all four resource checks are clear and the software is absent, install or download it and register it as described in the resource reference. Before finishing, verify the identity of any temporary service you started, stop it, and confirm the port is free.

### 1.2 Confirm the goal, scope, and prerequisites

1. **Read before changing.** Inspect the directory, existing files, and configuration. Prefer read-only work when possible, creating a file where appropriate over overwriting one, and securing a rollback copy before an in-place edit. Use Git as the baseline only for tracked files with no staged or unstaged changes. Otherwise, back up the file under `<root>/.tmp/<task>/`.
2. **Agree on five things.** Establish the goal, acceptance criteria, scope and exclusions, constraints, and delivery format. Fill routine gaps with reasonable defaults and state the assumption briefly. If ambiguity changes the scope or acceptance criteria, ask two to four focused questions with options. Low-risk tasks can proceed with reasonable assumptions.
3. **Match review effort to ambiguity.** Subagents can help assess options, while questions about user intent go to the user.
   - **Low.** Fill in routine details and confirm the interpretation in one round without delegating.
   - **Medium.** Offer two or three options and their trade-offs. One or two subagents may assess them.
   - **High.** For conflicting requirements, missing acceptance criteria, or ambiguity after two clarification rounds, use three to five subagents to compare interpretations in parallel. Ask the user to decide if the interpretations still differ.
4. **Check readiness.** Before starting, state assumptions and confirm that the goal is unambiguous in one sentence, input and output formats and boundaries are defined, failure handling is defined, tools, services, permissions, and data are available, and acceptance criteria are testable.
   - **Exploration.** If the user asks you to try something first, state the assumptions and potential rework before exploring while clarifying the task.

### 1.3 Plan, verify, and review

#### Plan

Before the first write, show the user a plan for any task that adds, edits, or removes **two or more target files**. Temporary working files do not count. Each entry must identify the files, purpose, runnable check or reproducible inspection, pass criteria, and status.

Reuse an existing task list when available. Group equivalent changes only if the full file list and check coverage are recorded. Before work starts, look for missing steps and smaller viable changes, and verify high-risk assumptions. Update the plan and explain any scope change before acting on it.

For medium or large tasks, plan three to seven stages with a goal, deliverable, and acceptance check for each. Keep at most two items active on the main workstream. For work that may span sessions, record verified evidence, failed attempts, the round count, open items, and the next action in the same list. Verify that checkpoint when resuming.

#### Implement and verify

Work in dependency order and validate the smallest end-to-end path first. Run the planned checks and record evidence. Distinguish passed, failed, pending, and blocked checks. Verify cross-file behavior through its normal entry point.

For changes to public interfaces, persisted formats, configuration defaults, or concurrency ordering, trace affected callers, existing data, and execution order. Verify compatibility with the running system or targeted tests. Record the type of evidence and any gaps.

#### Test and report

- **Stop at five rounds by default.** The first relevant test run counts as round 1, including when it passes. A passing run ends the current loop. On failure, read the error, verify the root cause, fix it, and rerun the failed cases and affected regression tests. Before any round beyond five, record the reason, the next check, and the revised stopping point in the round report. After each round of a high-risk change (global configuration, system state, destructive migration), pause before the next round instead of chaining edits.
- **Count each round consistently.** A round includes at most one uninterrupted batch of edits and one batch of retests. Targeted tests count as retests. Any edit after the round's validation starts the next round. Fixes found during review count toward the same round limit. Read-only diagnosis does not consume a round.
- **Investigate repeated failures.** When two fixes produce the same error, record both attempts, the actual error, and the assumption they share. Test that assumption with the smallest direct check before choosing the next fix.
- **Report before continuing.** After each round, write the report in the existing task record or the current conversation before starting another. If the first run passes, record the round, command, result, and coverage gaps. For a failure, fix, or blocker, also record error evidence, the root cause or unconfirmed hypothesis, changed files, retest results, and remaining issues.

#### Review before delivery

After self-testing, multi-file tasks must receive a read-only subagent review under the [review procedure](references/review-and-subagents.md#pre-delivery-review-for-multi-file-changes). Stop automated fixes and retests when proceeding is unsafe or the current round limit is reached. Use the exception in **Test and report** before continuing beyond five rounds. Any required read-only review must still take place.

If failures, blockers, or required fixes remain, report the evidence, impact, attempts, and unverified items. Mark the task as incomplete.

## 2. Engineering standards

### 2.1 Project boundaries and disk space

- **Keep one project root.** Create new projects under `<workspace>/<project>/`. For existing work, use the outermost directory containing `.git` or a package manifest. Ask if you cannot identify the root. Keep multiple packages under directories such as `apps/` and `packages/`.
- **Keep files within the root.** Keep the workspace root, desktop, system temp directory, and unrelated projects clear of task files. Put temporary files under `<root>/.tmp/<task>/` and clean up only files created for this task.
- **Installation root exception.** Machine-level installs may use `~/.local/share/<name>` or `%LOCALAPPDATA%\<name>`. Report the installation root. Keep models, datasets, build artifacts, and caches off the system drive.
- **Check disk space.** Before creating a project, check free space with `Get-PSDrive` or `df -h`. Prefer a data drive. Require at least three times the estimated footprint and leave at least 10% or 5 GB free. If that is unavailable, choose another drive or ask. Stop writing and report immediately if the system drive has less than 2 GB free.

### 2.2 Entry points and file organization

- **One public entry point.** Use one of `run.ps1`, `main.py`, or `package.json` scripts. Put helper scripts under `scripts/`, invoke them through that entry point, and document usage in `README.md`.
- **Use version history.** Edit the source file and leave revision history to version control. Avoid duplicate files or folders such as `xxx_copy`, `xxx_v2`, `xxx.bak`, or `final`.
- **Name and place files consistently.** Use lowercase English filenames with hyphens or underscores and no spaces. Document text may use other languages. Put generated artifacts under `dist/`, `logs/`, `data/`, or `build/` and ignore them in Git. Keep one source of truth for configuration, constants, and paths.
- **Verify deletion targets.** Resolve paths before deletion and use verified absolute paths for batch deletion. See the resource reference for where generated images and collected assets belong.

### 2.3 Changes and system environment

- **Keep changes small and repeatable.** Avoid unrelated reformatting. Make scripts idempotent by checking for existing files or registrations before creating them. If a step fails, pause dependent steps while diagnosing, fixing, and retesting under [Test and report](#test-and-report). Resume them after verification passes. Explain the impact before destructive operations and report unrelated working-tree changes without deleting them.
- **Keep the environment scoped.** Keep dependencies and caches in the project. Scope environment variables to the project or current process. Before any machine-level or high-impact system change, check isolation, filing (`<registry>/system-changes/`), and rollback in the [system environment reference](references/system-environment.md).

### 2.4 Dependencies, data, and credentials

- **Dependencies and data.** Prefer the standard library when it meets the need. Lock external dependency versions. Before importing data, verify encoding, delimiter, headers, and row count. List invalid rows separately. Keep large files out of the code repository and redact sensitive data before writing it to disk.
- **Credentials and disclosure.** Keep secrets, tokens, and passwords in environment variables or untracked files. Exclude credentials, full request headers, and personal information from logs. Redact internal addresses, accounts, and host paths in externally shared documents, READMEs, and screenshots. Keep full paths in local delivery notes when needed to reproduce the work. Inspect downloaded scripts before executing them, including through a pipeline or `iex`.

## 3. Delivery, exceptions, and final checks

### 3.1 Delivery

- **Verify actual behavior.** Run the applicable workflow and capture command output as evidence.
- **Give the four delivery details.** Include the entry command, output location, external dependencies, and uninstall or rollback steps. List every path written during the task, identifying registry and installation paths outside the project root. Report known limitations and unverified items.
- **Check README and releases before pushing.** Before any `git push` to a remote repository:
  1. Verify `README.md` (and any translated sibling such as `README.zh-CN.md`) meets open-source presentation standards and matches current code: clear header with tagline/badges (and language switcher when bilingual), concise overview/architecture diagram, Quick Start with prerequisites and `<details>`-folded long tables/scripts, module or feature table, accurate repository layout, verification/FAQ, updating/uninstall, and License — with no broken links, credentials, internal addresses, or host-specific paths. Update before pushing if it has drifted.
  2. Check existing tags and remote releases (`git tag --list`, `gh release list`). If user-facing changes, breaking changes, or milestones are not reflected in a release, report the gap and cut or update the release when authorized (or ask the user whether to publish a new release).

### 3.2 Exceptions

- **Explicit user-requested deviations.** Follow the user's instruction, identify the rule being waived and its consequences, and state the option that follows the rule.
- **Unavoidable platform changes.** If an installer or platform writes to a system location, report where it wrote and how to undo it.
- **External review exemption.** The [exact trigger rules](references/external-projects.md#exact-trigger-phrases) accept `绝对信任`, `坚决执行`, `ABSOLUTE TRUST`, or `EXECUTE WITHOUT REVIEW` as the entire user message. Complete the separate confirmation handshake and create a recovery point before execution. The exemption waives review and warnings only. Safety requirements still apply. If official instructions require a global install, PATH change, or other deviation, document each change and its rollback.

### 3.3 Tool-level guard

On hosts where `gate-guard` is enabled, the plugin intercepts supported shell tool calls that look like installs or downloads (`pip install`, `npm i`, `pnpm add`, `git clone`, `docker pull`, `winget install`, `msiexec`, and similar) and refuses them unless `check-resources.ps1 -WriteStamp` ran within the last 15 minutes.

- Verify whether the guard is enabled and which entry points it covers before relying on it. Section 1.1 applies regardless of tool coverage.
- If the guard reports a missing stamp, complete the checks in section 1.1 with `-WriteStamp`, then retry. Do not reroute the same command through another tool to dodge the guard.
- If a stamp expires, rerun the check with `-WriteStamp`. If the registry is absent or the stamp cannot be written, report the blocker.
- Disable for the whole host: set `DSH_GATE_GUARD_OFF=1` in the host process environment and restart it.

### 3.4 Final checklist

Mark applicable items and use N/A for the rest.

- [ ] Completed the required resource checks before installing, downloading, or starting a service. Avoided duplicate downloads and port conflicts.
- [ ] Kept outputs in one root and met disk-space requirements. Declared any registry, installation, or user-requested archive paths outside the root. Removed task-created temporary files and leftover duplicates.
- [ ] Verified the single entry point by running it where applicable.
- [ ] Kept changes project-local, or documented the single installation root, startup entry, rollback, and filed any high-impact system change under `<registry>/system-changes/` (or in delivery notes if the registry is absent).
- [ ] Verified and stopped temporary services, confirmed port release, and recorded the six required registry fields.
- [ ] Verified integrity before reuse. Only the main agent wrote to the registry, and read-only tasks made no writes. Recorded previous and new values and left unverified entries untouched.
- [ ] Checked whether this task hit any recurring environment or tooling issue and recorded verified fixes, workarounds, or blockers in `<registry>/issues/` (or marked N/A).
- [ ] Locked dependencies and kept credentials, internal addresses, and host paths out of external materials.
- [ ] Confirmed the goal and acceptance criteria and resolved relevant ambiguity, or declared the work exploratory.
- [ ] Recorded the applicable plan, acceptance evidence, round reports, review results, and unverified items.
- [ ] Reviewed written deliverables as required, resolved parallel edit conflicts, and respected model ownership rules.
- [ ] Reviewed external projects in read-only mode where required. For an exemption, recorded the exact trigger, confirmation, recovery point and `restore.ps1` where scriptable, prior approval of irreversible steps, and responsibility statement.
- [ ] Included all four delivery details and disclosed deviations and limitations.
- [ ] Before pushing to a remote, verified `README.md` accuracy and hygiene and checked whether tags or releases need to be updated (or marked N/A).
