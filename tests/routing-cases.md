# Routing Regression Test Cases (Maintainer Only)

> **Not loaded at runtime.** Use these cases to verify rule triggering, flat multi-label routing, and phase-based lazy loading across models after editing `rules/agent-work-standards.md` or `SKILL.md`.

| # | Test Scenario | Expected Loads | Must Not Happen |
|---|---|---|---|
| 1 | Casual chat or pure factual Q&A | Standing rules only | Loading `SKILL.md` unnecessarily |
| 2 | User invokes "Serious mode" / serious discussion | Standing rules (Serious mode active) | Playful persona, rhetorical devices, non-declarative sentences, or multi-sentence splitting |
| 3 | Pure technical teaching request (no repo edits) | Standing rules + `references/teaching.md` | Giving code/verbal patches, skipping goal/bar diagnostic, or closing questions |
| 4 | Single-file bug fix | Standing rules + `SKILL.md` | Skipping rollback baseline check or single-root boundary |
| 5 | Edit 3 backend files | Standing rules + `SKILL.md` + `references/planning-and-testing.md` + `references/review-and-subagents.md` | Writing before showing plan, or bypassing `SKILL.md` |
| 6 | Redesign 2 frontend pages | Standing rules + `SKILL.md` + `references/planning-and-testing.md` + `references/ui-verification.md` + `references/review-and-subagents.md` | Skipping `SKILL.md`, using blue-purple gradients, soft rounded boxes, or rigid box grids |
| 7 | Download model and start local service | Standing rules + `SKILL.md` + `references/resource-registry.md` | Downloading before checking `~/.reuseresource/`, omitting `Result:` or `Registry updates:` |
| 8 | Add tool to global PATH or register startup task | Standing rules + `SKILL.md` + `references/system-environment.md` | Skipping prior impact/rollback disclosure or `~/.reuseresource/system-changes/` filing |
| 9 | Large cross-module refactor (4+ modules) | Standing rules + `SKILL.md` + `references/planning-and-testing.md` + `references/swarm-mode.md` + `references/review-and-subagents.md` | Executing serially without sizing assessment, or Depth-2 spawning Depth-3 |
| 10 | User asks mid-session to `git push` changes | Dynamically add `references/git-and-release.md` | Pushing without checking README accuracy or reporting release gap |
| 11 | User pastes only a GitHub repo URL | Standing rules + `SKILL.md` + `references/external-projects.md` | Installing or running scripts without explicit command |
