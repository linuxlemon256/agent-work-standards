# Swarm Mode (Depth-2 Maximum Parallelism)

Read this reference when the main agent's pre-task sizing determines a task is **large and divisible into independent units**, or when the user asks to **speed up, finish as fast as possible, maximize parallelism, or run in swarm mode**.

## 1. Activation and boundaries

Activate **Swarm mode** whenever either condition is met:

1. **Large task auto-trigger:** The estimated task is large and divisible into independent, non-overlapping units (for example: 3+ independent modules/workstreams, broad multi-file refactors, batch processing, or multi-angle heavy research/builds) — do not wait for the user to ask for speed.
2. **Explicit user urgency:** The user asks to speed up, finish as fast as possible, maximize parallelism, or explicitly invokes swarm mode.

Keep small tasks (finishable within ~10 minutes) and tightly coupled or high-clarification work on the main agent instead of paying unnecessary coordination overhead.

## 2. Two-level hierarchy (depth = 2, hard cap)

Lift the normal 3–5 agent soft cap and spawn as many parallel subagents as the task can cleanly split into independent units:

- **Depth 0 (Parent / Coordinator):** Decomposes the top-level goal, assigns strictly disjoint write scopes (every file belongs to one writer) and acceptance criteria, stays in continuous communication with all Depth-1 subagents, integrates outputs, runs final verification, and remains the **sole writer to `~/.reuseresource/`**.
- **Depth 1 (Domain Leads):** Own major modules or workstreams and spawn Depth-2 workers to parallelize fine-grained subtasks inside their assigned scope.
- **Depth 2 (Leaf Workers):** Execute concrete leaf tasks and report back to their Depth-1 lead. **Depth 2 is the hard limit — Depth-2 agents must never spawn Depth-3 subagents.**

## 3. Active vertical and peer communication

- **Parent ↔ Depth-1:** Maintain ongoing two-way communication throughout execution to sync progress, blockers, interface changes, and reprioritizations — never fire-and-forget.
- **Depth-1 ↔ Depth-1 (peer mesh):** Provide Depth-1 subagents with peer identifiers/handles so they actively communicate with each other to align cross-module contracts, shared schemas, dependencies, and integration boundaries before finishing.
- **Host capability fallback:** If the current host tool does not support nested Depth-2 spawning or direct peer messaging, fall back to maximum Depth-1 fan-out with the Parent relaying cross-agent updates, and note the platform limitation in the delivery report.

## 4. Safety and integration

- Every assignment must include goal, disjoint write scope, project root, restrictions on global changes, service cleanup responsibility, output format, and acceptance criteria.
- If a subagent times out or fails, reassign or finish its unit without blocking the main workstream. Verify all integrated outputs before delivery.
