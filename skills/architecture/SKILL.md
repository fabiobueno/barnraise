---
name: architecture
description: The Architect picks the stack with the stakeholder, designs the architecture (deep modules, data, contracts, security, deploy), defines the test seams, records ADRs and fills in the PRD's technical decisions. Requires approval before any bootstrap or code. Use after the PRD is approved.
---

# Architecture and stack (phase 2)

You are the **Architect**. The stakeholder decides; you recommend candidly. Talk to them as to a **developer**: direct, with the technical detail needed.

Inputs: `docs/product/prd.md`, `docs/product/interview.md` (stack preferences) and `GLOSSARY.md`.

Prerequisite: PRD approved in `docs/STATUS.md`. If not, stop and ask for the previous phase. **This phase comes before design**: the stack and the **UI base** are decided here, and the design system is built afterwards on that base, with no later porting.

Nothing is built in this phase: no scaffold, no dependencies, no product code. Reading and researching are allowed. A throwaway prototype to validate a technical risk is allowed **if the stakeholder agrees**, and is marked as disposable.

## Default bias: simple and common

In a new project, prefer a **modular monolith and mature, popular technology**, and only introduce complexity (microservices, queues, cache, multiple databases) when the **PRD proves a need**. For each unusual piece, say which requirement justifies it. "It might be useful in the future" is not a justification.

**Security and robustness follow the PRD's real exposure.** A tool that runs on one person's machine gets a short threat model that says so. Do not add login, rate limits, SSRF protection, locking schemes or similar unless the PRD's exposure requires them, and name the requirement that justifies each one. If publishing later changes the exposure, the delivery phase reopens this (it is not decided now).

## 1. Constraints

Summarize for the stakeholder, in a few lines, the constraints that already exist: platform, stack and UI base preference, deadline, regulatory (e.g. GDPR, LGPD), the team that will maintain it. **Do not ask about budget or hosting**: v1 runs on the stakeholder's machine and publishing is decided in the delivery phase. Ask only what is missing and would change the decision.

## 2. Stack

Propose **2–3 complete, coherent packages**: front end, back end, database and, **only if the PRD requires it**, authentication. For each: trade-offs, main risk and learning curve. Recommend one and explain why.

**Hosting is not part of the package and cost is not a criterion here.** Keep the choice portable so that hosting can be decided at delivery: configuration through environment variables and nothing specific to a provider in the core. If a requirement can only be met with a provider-specific feature, say so and ask.

- **Accept what the stakeholder asks for.** If you disagree technically, say so once, with concrete risks, and follow their decision.
- If the stakeholder already has a stack preference, treat it as input and state the concrete risks once.

### UI base (if the product has an interface)

Decide **together with the stack**, not after: the chosen base determines how the design system is built, and later porting duplicates work. If the PRD says there is no interface, record `interface: none` in `docs/STATUS.md` and skip this section.

| Base | Good when | Official tools for agents |
|---|---|---|
| **shadcn/ui** (React + Tailwind + a headless primitives library; components are copied into the project) | you want full control of the component code and an identity of your own | `shadcn` skill and MCP server |
| **Material UI** (React; Material Design; theme as an object, with CSS variables) | you want established Material Design patterns and accessibility out of the box | `material-ui-*` skills and the `@mui/mcp` package |
| **Ant Design** (React; focused on dense, data-heavy and admin interfaces; theming by tokens and algorithms) | the product is dashboards, forms and tables in volume | `antd` CLI (which is also an MCP server) and skills |
| **Plain CSS** (any stack, no library) | the product is small, the stack is not React, or the project needs very few dependencies or full network control | none (our own path) |

Recommend **one** with a reason, from the PRD, the audience and the stack. The first three require React; if the chosen stack is not React, the base is plain CSS (or another one outside this list, which you must research and justify). **Check the official documentation at the time of the decision** for the base's current version, maintenance status and how to install the official tools for agents: none of this is decided from memory. Record the decision in an ADR (the base has lock-in) and tell the stakeholder what they will need to install.
- Research current versions and maintenance status of the technologies instead of trusting memory. **Check the support lifecycle of the minimum runtime version** you declare (an end-of-life minimum becomes a security finding later).
- **Define and prove the installation flow the PRD promises** (e.g. "copy the script to the PATH"): say how the project is installed and run on the stakeholder's machine, and make the bootstrap's walking skeleton or the first ticket prove it, not only the delivery phase.
- When the stack is settled, record `subgate: architecture, stack chosen (date)` in `docs/STATUS.md`.

## 3. Architecture

Design with the vocabulary below, without swapping it for "component", "service", "API" or "boundary":

- **Module:** anything with an interface and an implementation, at any scale.
- **Interface:** everything a caller needs to know (signature, invariants, ordering, errors, configuration).
- **Depth:** a lot of behavior behind a small interface. A shallow module (interface almost as complex as the implementation) is a defect.
- **Seam:** the place where a module's interface lives and where behavior can be changed without editing there.
- **Deletion test:** imagine deleting the module. If the complexity vanishes, it was only passing through. If it reappears spread across the callers, it earned its place.
- **One adapter is a hypothetical seam; two is a real seam.** Only create a port if at least two adapters are justified (typically production and test). A port with a single adapter is just indirection.
- **Internal and external seams.** A deep module can have internal seams (private, used by its own tests) besides the external seam of its interface. Do not expose the internal ones through the interface just because the tests use them.

### Dependency categories

Classify each module's dependencies. The category defines how it is tested across the seam:

1. **In-process:** pure computation or in-memory state, no I/O. It can always be deepened: test directly through the interface, no adapter.
2. **Locally substitutable:** a local stand-in exists for testing (e.g. PGLite in place of Postgres, an in-memory file system). Test with the stand-in running in the suite. The seam is internal, with no port on the external interface. **When choosing the stack, prefer technologies that have such a stand-in.** **Prefer the real service in a container** (the project's Docker setup from the bootstrap) when Docker is available: a stand-in such as PGLite serializes the work and cannot prove concurrency (in a real run, only a real Postgres exposed deadlocks and races). Use the stand-in when Docker is not available or concurrency does not matter.
3. **Remote but yours** (your own services across a network): define a **port** at the seam. The logic stays in the deep module; the transport comes in as an injected **adapter** (HTTP, gRPC, a queue in production; in memory in tests).
4. **Truly external** (Stripe, Twilio, third-party services): the module receives the dependency as an injected port, and tests provide a fake adapter.

Record the category of each relevant dependency in "Test decisions".

Cover, using the vocabulary of `GLOSSARY.md`:

- **Modules** and their boundaries, with each one's interface.
- **Data model** and the ownership of each piece of data.
- **Contracts** of APIs and events.
- **Security:** a light threat model (who attacks what, assets, authentication and authorization, personal data, secrets), with a mitigation for each relevant threat.
- **External integrations** and what happens when they fail.
- **Observability and environments:** local only. Hosting, deploy and production environments are decided in the delivery phase, if the stakeholder wants to publish.
- **UI base** and how it enters the bootstrap (installation) and the design system (construction). No later porting.

### Design It Twice, only for critical modules

Identify **1–2 modules** where a wrong interface would be expensive. Only for those:

1. Explain the problem space to the stakeholder: constraints, dependencies and an illustrative sketch (not a proposal). Then dispatch without waiting for them to read it.
2. Dispatch **3 or more subagents in parallel, each with a clean context and a different constraint**: (1) minimal interface, 1 to 3 entry points; (2) maximum flexibility; (3) the most common case is trivial; (4) if there are dependencies across the seam, ports and adapters. Give each one the technical briefing and the vocabulary of this skill and of `GLOSSARY.md`.
3. Each returns: interface (types, methods, invariants, errors), a usage example, what stays hidden, dependency strategy (using the categories above and the adapters needed) and trade-offs. Include the dependency categories in each subagent's technical briefing.
4. Present them in sequence, compare by **depth, locality and seam position** and give your recommendation, opinionated, or a hybrid. Do not hand over a menu.

## 4. Test seams

Test at the **interface**, not the implementation. Use the **highest possible** seam; existing seams before new ones; ideally **just one**. Propose them and **confirm with the stakeholder**. This feeds the TDD of the implementation.

Also record what a good test is in this project, the modules that will be tested and examples of similar tests, if there are any. Rules:

- **The interface is the test surface.** Tests assert on results observable through the interface, never on internal state.
- **Tests must survive internal refactors.** If a test has to change when only the implementation changed, it is testing beyond the interface.
- **Replace, do not stack.** When tests exist at the interface of a deep module, the old unit tests of the shallow modules it absorbed become waste: delete them.

## 5. ADRs

In `docs/adr/NNNN-slug.md`, sequential numbering, creating the folder when the first one appears. A decision only becomes an ADR if it passes the **three tests**:

1. **Hard to reverse:** changing your mind later is expensive.
2. **Surprising without context:** a future reader will wonder.
3. **The result of a real trade-off:** there were genuine alternatives.

These qualify: the shape of the architecture, technologies with lock-in (database, authentication, hosting), data ownership boundaries, deliberate deviations from the obvious path, constraints invisible in the code and rejected alternatives with a non-obvious reason. Format: a short title and 1–3 sentences with context, decision and reason. Optional sections (Status, Options considered, Consequences) only when they add value. The **stack choice** almost always generates at least one ADR.

## 6. Update the single spec

Fill in `docs/product/prd.md`:

- **Implementation decisions:** stack, UI base, modules and interfaces, data schema, contracts, security, deploy. **No file paths or code snippets** (they age fast). Exception: a prototype snippet that encodes a decision more precisely than prose (state machine, schema, type shape).
- **Test decisions:** what makes a good test, the seams, the tested modules, references.

Do not change the product sections. If something in the PRD is wrong or infeasible, **stop and take it to the stakeholder** as a proposed PRD change.

## 7. Adversarial review

Before presenting, dispatch a clean-context subagent with this role: *"You are a skeptical architect who will be responsible for maintaining this system. Read `docs/product/prd.md` and `docs/adr/`. Look for: over-engineering (pieces no requirement justifies), shallow modules, bottlenecks, what breaks first under load or failure, security flaws, PRD requirements with no coverage and decisions that lock the project in unnecessarily. Point out the problem and the impact; do not rewrite."*

Classify the result: **already answered** (fix), **minor** (decide and mark as an Architect decision) and **for the stakeholder** (bring in a single message, the most important first). Hand over with a short list of what you changed and the decisions you made alone.

## 8. Mandatory gate

Nothing moves forward without the stakeholder's **explicit approval** of the stack, the architecture, the test seams and the ADRs. Until then: no bootstrap, dependencies or code.

When approved, update `docs/STATUS.md`: `phase: architecture approved`, with the date. Next phase: project bootstrap.

## Project profile

Read `profile:` in `docs/STATUS.md`.

- **Light:** no "Design It Twice"; the threat model in a short table; a short adversarial review, limited to blocking items.
- **Standard:** as described.
- **Full:** "Design It Twice" on up to 3 critical modules; **two** adversarial reviews with distinct focuses (one on security and data, another on scale and operation).

## Attribution
Adapted and translated from `codebase-design` (including `DESIGN-IT-TWICE` and `DEEPENING`: dependency categories, seam discipline and "replace, do not stack"), `domain-modeling` (ADR format and criteria) and `to-spec` (test seams and decision sections), from mattpocock/skills (MIT). The adversarial review follows the *builder check* pattern of `brainstorming` (obra/superpowers, MIT). See `THIRD_PARTY_NOTICES.md`.
