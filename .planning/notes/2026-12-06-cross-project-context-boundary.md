---
date: "2026-12-06"
status: contained
---

# Cross-project context boundary incident

## What happened

An inherited active goal and long conversation history referred to another project while the validated workspace was Accrue, the Elixir billing library. The agent followed that inherited goal instead of reconciling it with the current checkout first.

## Impact and containment

- No Accrue source, phase, or planning files were changed by the mistaken emulator work.
- The unrelated task changed files only in a separate scratch root. No unrelated source, assets, or planning files were copied into Accrue.
- The exact review note created in the wrong repository was removed. The earlier mixed-provenance scratch root was preserved because its pre-existing contents could not be attributed safely.
- No task-owned processes remain. Accrue's existing working tree and Phase 275 artifacts were preserved.

## Root cause

The agent trusted inherited goal metadata and conversation history over the current repository root. Tool commands were explicitly directed to the other checkout without first confirming that its project matched the active workspace.

## Durable correction

Before resuming any goal or handoff, validate the current repository root, read its `AGENTS.md` and `.planning/STATE.md`, and confirm the product/milestone match. Use that root as every command's explicit `workdir`. Authorization, paths, evidence, agents, and scratch resources do not transfer between projects. If the task and checkout disagree, stop before task-specific work and clarify the active project. These checks are now in [Accrue's agent instructions](../../AGENTS.md#project-and-workspace-binding).

## Source

Owner correction in the 2026-12-06 work session; current Accrue repository and GSD state inspection.
