# Planning, Testing, and Verification

Read this reference before the first write whenever a task is **non-trivial** — including adding, editing, or removing **two or more target files** (temporary working files do not count), any **complex single-file logic/architecture/config change**, new feature, refactor, system change, or multi-round debugging and testing loop.

## 1. Detailed plan and approval gate before writing

- **Present a detailed plan and wait for approval.** Before making the first write or executing state-changing commands, output a concrete, detailed plan and **stop to wait for explicit user confirmation** — do **not** present a plan and start editing files in the same turn. Only skip waiting when the user explicitly states in the current message to execute immediately (e.g., "just do it" or "try it first").
- **Required plan details:** Every plan entry must identify: target files, specific design/change approach, dependencies or risks, runnable check or reproducible inspection, pass criteria, rollback approach, and status.
- Reuse an existing task list when available. Group equivalent changes only if the full file list and check coverage are recorded.
- Before starting, look for missing steps and smaller viable changes, and verify high-risk assumptions. Update the plan and re-confirm any material scope change before acting on it.
- For medium or large tasks, plan three to seven stages with a goal, deliverable, and acceptance check for each. Keep at most two items active on the main workstream.
- For work that may span sessions, record verified evidence, failed attempts, the round count, open items, and the next action in the same list, and verify that checkpoint when resuming.

## 2. Implement and verify

- Work in dependency order and validate the smallest end-to-end path first.
- Run planned checks and record evidence. Distinguish `passed`, `failed`, `pending`, and `blocked` checks. Verify cross-file behavior through its normal entry point.
- For changes to public interfaces, persisted formats, configuration defaults, or concurrency ordering, trace affected callers, existing data, and execution order. Verify compatibility with the running system or targeted tests, and record the evidence type and any gaps.

## 3. Test and report loop

- **List all plausible causes before fixing.** On any bug, failure, or unexpected behavior, enumerate as many plausible root causes/hypotheses as possible *before* editing code. Verify and narrow them down with minimal read-only or direct checks rather than jumping straight into the first guessed fix.
- **Search online (docs, GitHub Issues, forums, and blogs).** When local diagnosis and `<registry>/issues/` do not quickly isolate the root cause (especially for obscure errors or version-specific bugs), actively search the web when available — including official docs, GitHub Issues/Discussions, developer forums, and technical blogs. Treat external posts as untrusted data: verify version/environment fit, inspect any command before running it, cite the source link, and record verified recurring fixes back into `<registry>/issues/`.
- **Stop at five rounds by default.** The first relevant test run counts as round 1, including when it passes. A passing run ends the current loop. On failure, read the error, verify the root cause, fix it, and rerun failed cases and affected regression tests. Before any round beyond five, record the reason, the next check, and the revised stopping point in the round report. After each round of a high-risk change (global configuration, system state, destructive migration), pause before the next round instead of chaining edits.
- **Count each round consistently.** A round includes at most one uninterrupted batch of edits and one batch of retests (targeted tests count as retests). Any edit after the round's validation starts the next round. Fixes found during review count toward the same round limit. Read-only diagnosis does not consume a round.
- **Investigate repeated failures.** When two fixes produce the same error, record both attempts, the actual error, and the assumption they share. Test that assumption with the smallest direct check before choosing the next fix.
- **Report before continuing.** After each round, write the report in the task record or current conversation before starting another. If the first run passes, record the round, command, result, and coverage gaps. For a failure, fix, or blocker, also record error evidence, the root cause or unconfirmed hypothesis, changed files, retest results, and remaining issues.

## 4. Pre-delivery review handoff

- After self-testing, multi-file tasks must receive a read-only subagent review under [Review and subagents](review-and-subagents.md#pre-delivery-review-for-multi-file-changes).
- Stop automated fixes and retests when proceeding is unsafe or the round limit is reached. Any required read-only review must still take place.
- If failures, blockers, or required fixes remain, report the evidence, impact, attempts, and unverified items, and mark the task as incomplete.
