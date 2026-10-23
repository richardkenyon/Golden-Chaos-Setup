---
name: intelligent-agentic-solution-patterns
description: Golden asset patterns for building AI solutions — intelligent vs agentic fit, draft-review-execute HITL, capability mesh composition, tiered governance, and solution vs application framing. Use when designing, selling, or delivering enterprise AI solutions.
golden_asset: true
source_docs:
  - working_docs/Intelligent_Apps_vs_Agentic_Apps.md
  - working_docs/From_Intelligent_Apps_to_Capability_Mesh.md
---

# Intelligent & Agentic Solution Patterns (Golden Asset)

## Status: Golden Asset

This skill codifies the **core software and solution patterns** from the Intelligent vs Agentic and Capability Mesh papers. Treat it as a **golden asset** for solution design, architecture review, sales scoping, and delivery governance.

**Use when:** scoping a new AI feature, reviewing a proposal, choosing intelligent vs agentic, designing HITL, composing capabilities, or answering "why not just an agent?"

**Golden Chaos alignment:** ~62% exploration (fit, objections, composition options) / ~38% order (patterns, contracts, gates). Stay in the safe band: explore enough to pick the right pattern; lock down enough to ship defensibly.

---

## The meta-pattern: path knowability

Every other pattern hangs off one decision:

> **Is the execution path knowable in advance?**

| Answer | Primary pattern | Control flow owner |
|--------|-----------------|-------------------|
| Yes, same every run | Intelligent app / coded automation | Developer (design time) |
| Yes, with one smart step | Intelligent component in pipeline | Developer + bounded model call |
| No, depends on runtime discovery | Agentic orchestration | Model (runtime), over deterministic tools |

**Anti-pattern:** Agentifying a knowable path. Paying per-decision reasoning tax for work you could crystallize in code.

---

## Core software patterns

### 1. Control-flow ownership

**Pattern:** Explicitly assign who decides "what happens next" at each layer.

- **Intelligent:** Developer-authored graph (DAG, state machine, LangGraph with fixed edges).
- **Agentic:** Model chooses tools and loop termination within guardrails.

**Implementation signals:**
- Fixed `add_edge` / conditional edges with **code** predicates, not LLM routing (see RGL `graph.py`).
- Agent harness only where `check_*` functions cannot enumerate branches.

---

### 2. Intelligent component (single bounded judgment)

**Pattern:** One AI step inside an otherwise deterministic pipeline. Classify, extract, generate-one-schema, rank.

**Structure:**
```
deterministic → deterministic → [LLM: one call, schema-bound] → validate → deterministic → …
```

**Requirements:**
- Typed output schema (Pydantic, JSON Schema, `response_format`)
- Post-generation validation node (length, required fields, business rules)
- Bounded retry (counter + same or refined prompt), not unbounded agent loop

**Examples:** L1 narrative generation, invoice field extraction, ticket classification.

---

### 3. Crystallized intelligence (design-time AI)

**Pattern:** Use AI to **author** automation once; run **deterministic code** in production.

| Phase | Mechanism |
|-------|-----------|
| Build | AI-assisted script, pipeline, or codegen |
| Run | No model call; fixed logic |

**When:** Format stable, volume high, cost/latency sensitive.

**Anti-pattern:** Runtime agent for daily spreadsheet reconcile when a script suffices.

---

### 4. Hybrid skeleton (deterministic + agency islands)

**Pattern:** Default architecture for production systems.

```
[Code] → [Code] → [Optional AI island] → [Verify] → [Code] → [HITL?] → [Code]
```

- **Skeleton:** parse, validate, persist, render, post, audit log.
- **Islands:** only steps where judgment is genuinely required.
- **Org scale:** same pattern in capability mesh (mostly DAGs, agent layer at the edge).

---

### 5. Draft → Review → Execute (DRE / HITL gate)

**Pattern:** Separate **probabilistic drafting** from **deterministic execution**. Answers objection: "the whole workflow is probabilistic."

| Phase | Nature | Owner |
|-------|--------|-------|
| **Draft** | Probabilistic (AI) | Model produces visible artefact |
| **Review** | Human | Approve / edit / reject specific draft |
| **Execute** | Deterministic (code) | Fixed APIs, validation, SoR write, audit |

**Implementation:**
- Pipeline **interrupt** before side effects (Temporal signal, LangGraph interrupt, `needs_review` status).
- Human approves **artefact + action package**, not "the AI" abstractly.
- Post-approval path is **identical** on replay (idempotent, logged).

**Agent variant:** Agent proposes tool batch → human approves package → tools run deterministically.

---

### 6. Schema-bound generation + verification node

**Pattern:** LLM output is never trusted raw.

1. `response_format: json_object` or structured output API
2. Parse into domain models (Pydantic)
3. Dedicated **verify** node (schema + semantic checks)
4. Conditional edge: `valid` | `retry` (bounded) | `failed`

**Trust building:** This pattern is how you earn trust without full autonomy.

---

### 7. Evidence and citation grounding

**Pattern:** Every material claim traceable to source.

- Workbook / SoR cited for figures
- Web results cited for narrative context (title, URL)
- Citations stored alongside generated content for reviewer UI

**Implementation:** `build_citations(extracted, search_results)` always includes primary source even when search is off.

---

### 8. Capability contract (not standalone app)

**Pattern:** Publish **capabilities**, not siloed apps.

**Mandatory contract fields:**
- Input / output types
- Data classification (read/write scope)
- Side effects declared (writes SoR? sends email?)
- Owner, version, eval status

**Anti-pattern:** UI + private DB + no schema = MS Access silo.

---

### 9. Capability registry + mesh

**Pattern:** Composable enterprise substrate.

```
┌─────────────────────────────────────┐
│  Orchestration (DAG and/or agent)   │
└─────────────────────────────────────┘
              │ discovers
┌─────────────────────────────────────┐
│  Capability registry (contracts)    │
└─────────────────────────────────────┘
              │ runs on
┌─────────────────────────────────────┐
│  Platform rails (identity, gateway, │
│  observability, secrets, promotion) │
└─────────────────────────────────────┘
```

**Individual capabilities:** small, testable, owned. **Mesh:** reuse, composition, governance inherited from platform.

---

### 10. Dual orchestration modes

| Mode | When | Implementation |
|------|------|----------------|
| **Deterministic DAG** | Path known | LangGraph fixed graph, Temporal workflow, Step Functions |
| **Agent over catalog** | Path unknown | Agent selects from registry; tools remain deterministic |

Same capabilities serve both modes (RGL: tearsheet pipeline vs portfolio monitor).

---

### 11. Tiered governance (blast radius)

| Tier | Scope | Minimum bar |
|------|-------|-------------|
| **Sandbox** | Personal / isolated | Experiment; no promotion without review |
| **Team** | Business unit | Owner, contract, basic evals, repo |
| **Enterprise** | SoR, regulated, customer-facing | Full SDLC, SLAs, security review, continuous eval |

**Promotion is a gate.** GL-posting capability cannot live in sandbox tier.

---

### 12. Platform substrate (centralize rails, decentralize logic)

**Platform owns:** identity, model gateway, orchestration runtime, registry, observability, cost attribution, secrets, CI templates.

**Domain teams own:** business rules, prompts, schemas, domain evals, capability implementations.

Governance **inherited**, not reinvented per app.

---

### 13. Eval-as-promotion-gate

**Pattern:** No enterprise promotion without regression set that must pass.

- Fixture portfolio for domain (e.g. representative workbooks)
- Behaviour checks, not demo vibes
- Block promotion on schema/render/citation regressions

Pairs with **trust objection:** trust is earned by repeated verified passes, not by labels.

---

## Solution patterns (commercial + delivery)

### 14. Solution vs application

| | Application | Solution |
|---|-------------|----------|
| **Unit of value** | Artefact shipped | Outcome sustained |
| **Done means** | Deployed, documented | Owner named, run-state stable, outcome measured |
| **Includes** | Code, UI, deploy | Process, data, composition, governance, adoption |

**Sell solutions. Build applications as composable parts.**

**SOW test:** If the proposal is one app and the brief is an operating outcome, scope is wrong (blender vs kitchen).

---

### 15. Three automation economics (scope pricing)

| Mode | Price conversation |
|------|-------------------|
| AI-authored code | Build once, run free |
| Intelligent component | Per-run bounded AI cost |
| Agentic controller | Per-decision variable cost + eval/ops overhead |

Scope and price to the **mode**, not generic "AI."

---

## Pattern selection checklist

Before build or sale:

1. **Path knowable?** → DAG + intelligent components
2. **Stakes / regulated?** → DRE mandatory; bias deterministic
3. **Human gate defined?** → What artefact do they approve before execute?
4. **Capability or silo?** → Contract + registry entry?
5. **Which tier?** → Match controls to blast radius
6. **Trust mechanism?** → Schema, citations, evals, audit (name them)
7. **Solution or app?** → Outcome + owner + run-state in scope?

---

## Objection → pattern map

| Objection | Response pattern |
|-----------|------------------|
| "Need to trust AI first" | Intelligent component + verify + eval + tiered promotion (#2, #6, #11, #13) |
| "HITL impossible, all probabilistic" | DRE: draft AI, execute code (#5) |
| "AI kills Managed Services" | Business repositioning; MS owns run-state, assurance, exceptions (#14); technical patterns enable **trusted** automation, not unconstrained autonomy |

---

## Reference implementations in repo

| Pattern | Example |
|---------|---------|
| Fixed LangGraph DAG | `rgl-pdfgen-internal/worker/app/agent/graph.py` |
| Schema-bound generation | `worker/app/tools/generate_content.py` |
| Verify + bounded retry | `nodes.py` → `verify_output_node`, `check_verification` |
| DRE / review gate | `api/app/routers/batch_items.py` → `/review` |
| Citations | `worker/app/tools/web_search.py` → `build_citations` |
| Capability-style tools | `worker/app/tools/*` (parse, validate, generate, render) |

---

## Related golden assets

- `pacific-agentic-architecture.md` — hexagonal API, ports/adapters, production agentic backend
- `decision-architecture.md` — multi-gate decisions, audit trails
- `multi-agent-coordination.md` — when multiple agents coordinate
- `regulatory-compliance.md` — high-stakes / fiduciary contexts

## Source papers (working docs)

- `Intelligent_Apps_vs_Agentic_Apps.md` — fit, trust, HITL, MS objection
- `From_Intelligent_Apps_to_Capability_Mesh.md` — composition, registry, solution selling
