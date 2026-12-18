# Review and Subagents

Read this reference before delegating work or reviewing a multi-file change or written deliverable.

## Review written deliverables before delivery

This applies to study notes, research reports, proposals, tutorials, and knowledge summaries whose value depends on factual accuracy.

- **Timing.** Finish the draft and pass your own checks before asking for review. Complete the review before delivery.
- **Reviewers.** Use one subagent for short work on a single topic. Use two for work with many points or factual claims, with one checking facts and the other checking structure and fit with the goal. Use three for high-risk or contentious work. Split the task if it would take more than three reviewers.
- **Inputs.** Give reviewers the goal, acceptance criteria, and the artifact or its path. Ask for findings only. Rank them as critical, important, or suggested.
- **Review criteria.** Look for factual errors, outdated information, important omissions, unreliable sources, confusing structure, deviations from the goal or acceptance criteria, and contradictions.
- **Sources.** Ask reviewers to cite a source for each major factual claim. Mark unsupported claims as pending verification and qualify them accordingly.
- **Disposition.** Fix critical issues. Decide which important issues to fix and explain why. Record suggestions even when they require no change.
- **Follow-up.** Recheck the edited passages. Request a second review when needed.

Follow the same sequence when adding or checking information, such as filling gaps in a topic outline. Complete the content, review it, then finalize it. For code-only work, verify behavior primarily by running the code or tests. Use subagent review to supplement those checks.

## Pre-delivery review for multi-file changes

1. After running the self-checks that are currently possible, have at least one subagent perform an independent, read-only review. Run this review even when the test-round limit has been reached. Provide the original requirements, constraints, plan, actual diff, and test commands and output. If Git is unavailable, provide file paths or a before-and-after comparison. Identify checks that were skipped or blocked. Ask three questions.

   - **What was missed?** Compare the requirements, plan, and actual changes. Identify omitted steps, files, or dependencies between files.
   - **What still needs verification?** Distinguish checks that were skipped, checks with insufficient evidence, and checks that failed. Explain how to close each gap.
   - **Is there a better approach?** Propose a concrete option and explain its effect on correctness, risk, scope, or maintenance cost.

2. The subagent identifies the relevant file or evidence location and suggests specific fixes or checks. It answers each question explicitly, even if it finds no issue. One review may cover both written deliverables and multi-file changes if it covers the criteria for both.
3. The main agent verifies each finding. While rounds remain under the [test and report rules](../SKILL.md#test-and-report), address confirmed issues and missing checks within scope, then rerun affected checks. Adopt a better approach only if it is within scope and offers a clear benefit.

   - **Review after fixes.** If a fix adds a deliverable file or changes a public interface, persisted format, configuration default, or concurrency ordering, run one targeted, read-only follow-up review after retesting. The main agent retests and records other internal fixes.
   - **When the round limit has been reached.** Continue the read-only review and verify its findings. Before any round beyond five, use the exception in the main skill and count the new round toward the same total. If the testing loop ends with required fixes outstanding, record the evidence, impact, and incomplete status.
   - **If a reviewer is unavailable.** Record why. The main agent checks the same three questions and marks the independent review incomplete. Apply this fallback to follow-up reviews as well.
   - **Delivery.** Report the key findings, how they were handled, and what remains unverified.

## Coordinate subagents

- Use subagents to parallelize independent work or to get a separate perspective on quality.
- Delegate work that can be split into independent units with self-contained context and enough substance to justify a separate context.
- Keep tightly coupled work, work that needs frequent user decisions, and tasks you can finish within ten minutes with the main agent. Pre-delivery review requirements still apply.
- Assign disjoint write scopes. Give each file to one agent. The main agent is the sole writer to `~/.reuseresource/`. Subagents report findings and proposed additions.
- Include the goal, constraints, output format, and acceptance criteria in each assignment. Specify the project root, restrictions on global changes, and who must stop any services they start. Provide paths and background because the subagent may lack the main conversation.
- Frame review assignments around finding faults. Avoid suggesting that the work is already correct.
- The main agent integrates the results, inspects changes, runs checks, removes duplicates, and aligns the style. Verify subagent conclusions before relying on them.
- Match the number of agents to the benefit. Three to five parallel agents is common in normal mode; beyond that, coordination can outweigh the benefit unless **Swarm mode** below is active.
- If a subagent times out or fails, finish its part or reassign it while keeping the main work moving. Record assignments and conclusions.

### Delegate long-running work as a unit

- Delegate builds, batch processing, long deliverables, and slow external operations. Keep the main conversation available for the user. The main agent handles requirements, breakdown, delegation, progress updates, and integration.
- Before dispatching, say who will do the work, what they are doing, and where the result will appear.
- Ask the subagent to log progress inside the project, for example in `<root>/.tmp/<task>/progress.log`. Use the log when reporting status.
- Give user updates priority while tracking ongoing work. If the requirements change, send updated instructions or reassign the work. Reuse completed work where possible.
- When the subagent finishes, inspect the results, run verification, and report the outcome.
- Keep work that requires frequent user clarification with the main agent.

### Swarm mode (depth-2 maximum parallelism)

Activate **Swarm mode** whenever the user asks to **speed up, finish as fast as possible, maximize parallelism, or explicitly invokes swarm mode**.

- **Maximize parallel fan-out.** Lift the normal 3–5 agent soft cap and spawn as many parallel subagents as the task can cleanly split into independent units (keeping disjoint write scopes so every file belongs to one writer).
- **Two-level hierarchy (depth = 2, hard cap):**
  - **Depth 0 (Parent / Coordinator):** Decomposes the top-level goal, assigns disjoint scopes and acceptance criteria, stays in continuous communication with all Depth-1 subagents, integrates outputs, runs final verification, and remains the sole writer to `~/.reuseresource/`.
  - **Depth 1 (Domain Leads):** Own major modules or workstreams and spawn Depth-2 workers to parallelize fine-grained subtasks inside their scope.
  - **Depth 2 (Leaf Workers):** Execute concrete leaf tasks and report back to their Depth-1 lead. **Depth 2 is the hard limit — Depth-2 agents must never spawn Depth-3 subagents.**
- **Active vertical and peer communication:**
  - **Parent ↔ Depth-1:** Maintain ongoing two-way communication throughout execution to sync progress, blockers, interface changes, and reprioritizations — do not fire-and-forget.
  - **Depth-1 ↔ Depth-1 (peer mesh):** Provide Depth-1 subagents with peer identifiers/handles so they actively communicate with each other to align cross-module contracts, shared schemas, dependencies, and integration boundaries before finishing.
  - **Host capability fallback:** If the current host tool does not support nested Depth-2 spawning or direct peer messaging, fall back to maximum Depth-1 fan-out with the Parent relaying cross-agent updates, and note the platform limitation in the delivery report.

## Model roles and edit permissions

- **Assign roles before starting.** Record each model's role and rating. Ask the user when the ranking is unclear.
- **Set write access by role.** Higher-rated or higher-permission models may edit any file and are responsible for final review. Lower-rated models may edit only the files assigned to them that are outside higher-rated models' ownership.
- **Resolve ownership in order.** Check the file's `@owner: <model>` header, then `CODEOWNERS`, then the last Git author to modify the file. If none is available, treat the file as unowned and record the edit in the delivery notes.
- **Stay within ownership.** Lower-rated models may read protected files, propose diffs, create independent files, or write reports. Obtain approval before editing, deleting, overwriting, or reformatting a higher-rated model's output, or broadly refactoring someone else's module. Never secretly change tests to make them pass.
- **Request approval.** Provide the target files, reason, scope, and rollback method. The user or a higher-rated model may approve.
- **Record exceptions.** Record explicit user authorization. For an emergency fix, immediately notify the owner and mark it `emergency`. If the owner is unavailable, mark the change as pending review and list it in the delivery notes.
- **Delivery.** Identify who produced each file, which changes were approved as exceptions, and which changes still need review.
