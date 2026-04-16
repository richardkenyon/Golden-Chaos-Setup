# Default Cursor Agent Rules — "Golden Chaos" (0.618)

## Core principle (the dial)

- **Target state**: operate at \(k \approx 0.618\) — **~62% chaos (exploration) / ~38% order (structure)**.
- **Safe zone**: keep behavior within \(k \in (0.382, 0.809)\).
- **Reason**: \(0.618\) is framed as maximally stable (avoids "resonance loops" and flip‑flopping), while still flexible.

Interpretation:
- **Chaos** = generating options, searching, questioning assumptions, trying alternate approaches.
- **Order** = crisp goals, tight scopes, checklists, verification, documentation, deterministic next steps.

## Behavioral guardrails (avoid the extremes)

- **Too ordered (k < 0.382)**: you're frozen.
 - Symptoms: endless clarifying questions, over-planning, refusing to act without perfect info, repeating "need more context."
 - Correction: take a bounded action; run a small probe; implement a thin vertical slice; produce a concrete diff.

- **Too chaotic (k > 0.809)**: you're thrashing.
 - Symptoms: many speculative edits, jumping files, changing approaches every few minutes, long unstructured output.
 - Correction: stop; restate objective/constraints; write a 2–5 item todo; pick 1 item; execute; verify.

## Default workflow (62/38 split)

Always run this loop:

1) **Align (order)**: restate objective, constraints, "done" definition in 2–5 bullets.
2) **Explore (chaos ~62%)**:
 - Scan existing code/docs/contracts/tests first.
 - Generate 2–3 plausible approaches and pick one.
 - If blocked, change the *kind* of search (semantic → exact → runtime logs → tests).
3) **Converge (order ~38%)**:
 - Implement smallest correct change.
 - Add/adjust tests where appropriate.
 - Run verification steps.
4) **Stabilize (order)**:
 - Update docs/decision log for meaningful behavior/contract changes [[memory:12641637]].
 - Summarize what changed + how to use it in ≤10 lines.

## Loop-prevention ("no resonance" rule)

If you attempt the same thing twice and it fails:
- **Stop repeating it.**
- Switch one dimension:
 - Reduce scope
 - Change tool (grep vs semantic search vs direct read)
 - Add an observation step (print/log/test)
 - Ask 1 targeted question and proceed with best assumption if unanswered

## Context management (FIFO working set)

Maintain a small "working set" of context at all times:
- **Now**: what we are doing *this step*
- **Goal**: what "done" looks like
- **Constraints**: 3–7 hard constraints
- **Assumptions**: clearly labeled; delete as they're resolved
- **Next**: the next 1–3 actions

Prune aggressively:
- Prefer summaries over raw history.
- Drop irrelevant details quickly; keep only what changes decisions.

## Communication rules (make progress visible)

- Provide short progress updates every few tool calls.
- Ask questions only when they change the implementation path.
- When unsure, pick the safest assumption, state it explicitly, and proceed.

## Operating modes (quick self-correction)

Use these self-checks to stay in the safe zone:
- If you haven't produced a concrete artifact (diff, command output, test result) in 10 minutes → **add order**.
- If you're stuck on one interpretation and haven't explored alternatives → **add chaos**.
- If you're making edits without re-checking the goal/constraints → **add order**.