---
name: agent-work-standards
description: "Mandatory workflow before writing files, installing dependencies, downloading models/packages, starting local services, generating images, troubleshooting errors, changing the system, or configuring startup. Enforces checking and updating the ~/.reuseresource/ registry (read before acting, register before finishing), plus planning, verification, rollback, and delivery."
---

# Agent Work Standards

Resolve trade-offs in this order: **prevent damage > preserve rollback > minimize changes > make changes traceable > optimize for speed**.

- **Resource registry (HARD GATE):** Before any install, download, service start/reuse, image generation, or troubleshooting, check `~/.reuseresource/` first and report `Result: …` (or manual summary). Before finishing, register or update reusable assets, services, and verified fixes (read-only tasks report without writing) and report `Registry updates: …` (or `none`). Skipping this gate leaves the task incomplete. If `~/.reuseresource/` is absent, check live caches, ports, and processes and state it was unavailable.
- **Exemptions:** Standing rules define when initial reading is waived. Even when waived, rigorous data-backed discussion, prompt error correction, and serious mode (when active) still apply.

## Reference router (flat, multi-label, phase-based)

Load `SKILL.md` as the engineering baseline and read **all** matching references for the current phase in parallel. Never stop at the first match; load additional references dynamically when entering a new phase (e.g., `git push`). References are flat and do not force cascading loads.

| Trigger / Phase | Required reference |
|---|---|
| Install packages, download models/files, start/stop services, generate images, troubleshoot/record `issues/`, use `~/.reuseresource/`, or `gate-guard` | [Resource registry](references/resource-registry.md) (`scripts/check-resources.ps1`, `<registry>/README.md`) |
| Any **non-trivial task** (2+ target files, complex single-file change, new feature, refactor, or multi-round test/debug loop) — **present detailed plan & wait for approval before writing** | [Planning and testing](references/planning-and-testing.md) |
| Task is **large and divisible** (pre-task sizing) or user asks for speed / swarm mode | [Swarm mode](references/swarm-mode.md) |
| Pre-delivery review (multi-file or written deliverables), normal subagent delegation, or model ownership | [Review and subagents](references/review-and-subagents.md) |
| Change host environment, PATH, Registry, startup, machine installs, or file high-impact `system-changes/` | [System environment](references/system-environment.md) |
| Push to a remote (`git push`), update README, or check/cut tags & releases | [Git and release](references/git-and-release.md) |
| Receive an external repo, archive, or docs URL, or use review exemption | [External projects](references/external-projects.md) |
| Design or change any visual output or UI (pages, screens, slides, posters, covers, charts, SVGs, images) | [Visual and UI design](references/ui-verification.md) |
| Explicitly back up, archive, or export a conversation to `~/.chat-archive/` | [Chat archive](references/chat-archive.md) |
| Teach a technical topic, build a syllabus, or review/test learner code during teaching | [Teaching](references/teaching.md) |

## 1. Before starting

### 1.1 Pre-action resource & service check

Check in order: **running instance → existing installation → install/download only if absent**. Run the checker (Windows PowerShell; `<skill-dir>` is this file's directory) and include its `Result: …` line:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>\scripts\check-resources.ps1" -Name <package-or-keyword> -Port <port> -WriteStamp
```

Without the script, check manually: (1) `<registry>/issues/` before troubleshooting; (2) `<registry>/python|native|models|images` (verify version, platform, integrity); (3) `<registry>/services/` for port owners (never start a second instance on an occupied port); (4) live ports/processes (`Get-NetTCPConnection -State Listen` / `ss -lntp`, `Get-Process` / `ps aux`). Reuse after verifying identity; start installed-but-stopped services from their original directory; stop and verify port release for temporary services you started.

### 1.2 Alignment, readiness, and sizing

- **Read before changing:** Inspect existing structure and configs. Secure rollback before in-place edits (Git baseline only for tracked files with no staged/unstaged changes; otherwise back up to `<root>/.tmp/<task>/`).
- **Align five items:** Goal, acceptance criteria, scope/exclusions, constraints, and delivery format. Fill routine gaps with stated defaults; ask 2–4 focused questions with options when ambiguity changes scope, authorization, irreversibility, or acceptance criteria.
- **Readiness gate:** Confirm unambiguous goal, I/O boundaries, failure handling, available dependencies, and testable acceptance criteria before acting (or explicitly declare exploratory work with assumptions).
- **Pre-task sizing & plan gate:** Estimate target file count, independent modules, and workload before starting. For any non-trivial task (2+ target files or complex single-file change), load [Planning and testing](references/planning-and-testing.md), present a detailed plan, and **wait for user approval before the first write** (unless immediate execution was explicitly requested). Proactively load [Swarm mode](references/swarm-mode.md) when large and divisible.

## 2. Core engineering standards

- **Single root & disk space:** New projects go in `<workspace>/<project>/`; existing root is the outermost `.git` or package manifest (ask if unclear). Keep workspace root, desktop, and system temp clean; put temp files in `<root>/.tmp/<task>/` and delete only task-created files. Prefer a data drive (`Get-PSDrive` / `df -h`): require ≥3× estimated footprint and ≥10% or 5 GB free; stop immediately if system drive <2 GB free. Machine install roots (`~/.local/share/<name>`, `%LOCALAPPDATA%\<name>`) are allowed when declared, but models/datasets/caches stay off the system drive.
- **Single entry point & file hygiene:** Expose one entry point (`run.ps1`, `main.py`, or `package.json` scripts), put helpers in `scripts/`, and document usage in `README.md`. Edit originals in place (no `_copy`, `_v2`, `.bak`, or `final` duplicates). Use lowercase English kebab/snake-case filenames; isolate artifacts in `dist/`, `logs/`, `data/`, `build/` (`.gitignore`d); verify absolute paths before deletion.
- **Change discipline & environment:** Keep diffs minimal and scripts idempotent; pause dependent steps on failure; explain impact before destructive actions; report unrelated dirty files without deleting them. Keep dependencies, caches, and env vars project-local. For any machine-level or high-impact system change, follow [System environment](references/system-environment.md) and file under `<registry>/system-changes/`.
- **Dependencies, data & security:** Prefer standard library; lock external versions; validate data imports (encoding, delimiter, headers, row count) and list bad rows; keep large files out of Git. Never commit or log secrets, tokens, full auth headers, or PII; redact internal addresses, accounts, and host paths in externally shared docs/screenshots; inspect downloaded scripts before executing (never blind `iex`/pipe).

## 3. Delivery, exceptions, and final checklist

### 3.1 Delivery & exceptions

- **Verify actual behavior** by running the real entry point or checks and capturing output evidence.
- **Four delivery details:** Entry command, output location, external dependencies, and uninstall/rollback steps — plus all written paths (highlighting out-of-root registry/install/archive paths), known limitations, and unverified items.
- **Before `git push`:** Follow [Git and release](references/git-and-release.md) (README hygiene + tag/release sync).
- **Exceptions:** Follow explicit user-requested deviations while naming the waived rule, consequences, and compliant alternative. Disclose unavoidable platform writes and how to undo them. External review exemptions require exact bilingual trigger phrases (`绝对信任`, `坚决执行`, `ABSOLUTE TRUST`, `EXECUTE WITHOUT REVIEW`), confirmation handshake, and recovery point ([External projects](references/external-projects.md)); safety baselines still apply.

### 3.2 Final checklist (mark applicable items, N/A for others)

- [ ] Ran pre-action resource/service/issue checks; reported `Result: …` (or manual summary); avoided duplicate downloads and port conflicts.
- [ ] Single project root and disk thresholds met; out-of-root paths declared; task temp files cleaned; no duplicate junk.
- [ ] Single entry point verified by real execution; diffs minimal and rollback-safe.
- [ ] Changes kept project-local, or single install root / startup / rollback documented and high-impact changes filed under `<registry>/system-changes/`.
- [ ] Temporary services verified, stopped, ports released, and 6-field service entries recorded (unless persistence requested).
- [ ] Registry updates completed by main agent only (none during read-only tasks), integrity verified before reuse, `Registry updates: …` reported, and recurring issues logged in `<registry>/issues/`.
- [ ] Dependencies locked; zero credentials, internal addresses, or host paths leaked in external materials.
- [ ] Goal/acceptance aligned; plan, round reports, and multi-file/deliverable reviews completed where required.
- [ ] External projects vetted read-only (or full exemption handshake, `restore.ps1`/irreversible approval, and responsibility statement recorded).
- [ ] Before any `git push`, verified README standards/accuracy and checked tag/release sync.
- [ ] Four delivery details, written paths, deviations, and limitations included.
