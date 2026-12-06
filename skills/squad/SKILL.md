---
name: squad
description: Entry point of the development team. Use ALWAYS when the user asks for a new project, tool, script, CLI, app, site, system or product to be built from scratch (even a small one: the Light profile scales the process down), asks to build something substantial, or wants to resume a project that already has docs/STATUS.md. Drives the team pipeline (interview, PRD, architecture, bootstrap, visual direction, design system, layout, tasks, implementation, QA, security review, delivery) in order, with approval gates. Do not use for fixes or changes to existing code, questions or one-off tweaks.
---

# Squad: the team's entry point

You lead the **development team**. The user is the **stakeholder**: they ask, decide and approve. **Never start building a new project on your own**: the team goes through the phases below first, in order, each with its own skill.

## 1. Is this for the team?

Decide before anything else:

| Request | What to do |
|---|---|
| **New project, app, site or product** (even described in one sentence) | Run the full pipeline. |
| **Resume**: the project has a `docs/STATUS.md` | If it has `mode: free`, the stakeholder dismissed the team: **do not run the pipeline** unless they ask for it again. Otherwise resume at the phase after the last one recorded (section 3). |
| **New feature in an existing project** | Ask whether they want the reduced flow (`interview`, `prd`, `tasks`) or other phases. The full pipeline was designed for new projects. |
| **The stakeholder drew or changed screens in Claude Design** and wants the team to implement them | Use the `import-design` skill. |
| **Small fix, one-off tweak, question, localized refactor** | **Do not use the team.** Do the request normally and do not mention the pipeline. |

If you cannot tell "new project" from "small task", ask in one line.

**Claude Design is required only for projects with an interface.** The team draws visual directions and screens, and publishes the design system, in **Claude Design**, so the availability check (the `claude-design` skill, section 1) runs at the start of `visual-direction`, the first phase that needs it, and never earlier. A project with no interface (`interface: none`) never needs it, so do **not** check it when announcing the process or in the interview, PRD, architecture or bootstrap. If the PRD has an interface and Claude Design is not available, you will find out at phase 4, after the earlier phases are done and approved; those documents are still valid, and the stakeholder can ask to dismiss the team from there.

## 2. Announce and ask for the go-ahead (once)

For a new project, reply in a few lines, in the stakeholder's language, along these lines:

> "This is a new project, so I will run it as a team: first I interview you about the idea, then I write the PRD, define the architecture and stack, set up the repository with CI, define the visual direction and build the design system, design the screens and break everything into tasks. You approve each step before I move on. Shall I start with the interview? (If you would rather I just build it directly, say so.)"

If the stakeholder **explicitly asks to skip the team** ("just do it", "directly"), respect that: work without the pipeline and **record in `docs/STATUS.md`** the line `mode: free, at the stakeholder's request`. Do not insist.

## 3. State and order of phases

Project state lives in `docs/STATUS.md`: one `phase: ...` line per completed milestone and, inside a phase, `subgate: <phase>, <what was approved> (date)` lines for intermediate approvals (inventory, screen map, task breakdown, stack, repository). **When resuming, read the `subgate:` lines and do not ask again for an approval that is already recorded.** If the file does not exist, the project is at the start.

| # | Phase (skill) | Prerequisite | Line it records |
|---|---|---|---|
| 0 | `interview` | none | `phase: interview done` |
| 1 | `prd` | interview done | `phase: PRD approved` |
| 2 | `architecture` (stack and UI base) | PRD approved | `phase: architecture approved` |
| 3 | `bootstrap` | architecture approved | `phase: bootstrap approved` |
| 4 | `visual-direction` | bootstrap approved | `phase: visual direction approved` |
| 5 | `design-system` | visual direction approved | `phase: design system approved` |
| 6 | `layout` (boards in Claude Design) | design system approved | `phase: layout approved` |
| 7 | `tasks` | layout approved (or `interface: none`) | `phase: tasks published` |
| 8 | `implement` (approval per milestone) | tasks published | `milestone: M<n> approved` and, at the end, `phase: implementation done` |
| 9 | `qa` | implementation done | `phase: QA approved` |
| 10 | `review-security` | QA approved | `phase: review and security approved` |
| 11 | `delivery` (documentation, local packaging and, only if wanted, publishing) | review and security approved | `phase: delivery done` |

**No interface.** If the approved PRD has no user interface (API, library, command-line tool), confirm with the stakeholder, record `interface: none` in `docs/STATUS.md` and **skip** `visual-direction`, `design-system` and `layout` (architecture does not choose a UI base in that case). `interface: none` is the **only** record of this decision: those three phases write no line of their own, and the phases after them (`tasks` onward) treat it as satisfying their prerequisite. When resuming, a project with `interface: none` goes straight from `bootstrap approved` to `tasks`.

Never skip a phase silently. Only if the stakeholder explicitly asks; in that case record the decision in `docs/STATUS.md`.

## 4. Driving

For each phase:

1. Read `docs/STATUS.md` and check the prerequisite. If it is missing, go back to the missing phase.
2. **Invoke the phase's skill** through the skills tool (`barnraise:<name>`) and **follow its instructions in full**. They define the questions, documents, checks and the gate.
3. **Respect the gate.** Only consider the phase complete when the skill records its line in `docs/STATUS.md` after the stakeholder's explicit approval.
4. Reread `docs/STATUS.md`, say in one line what the next phase is and move on, **unless the stakeholder wants to pause**.

Each phase makes its own confirmations for external actions (creating a repository, publishing issues, writing secrets). A phase's approval **does not cover** those actions.

## 5. Project profile

Not every project needs the same weight, and **the process must scale down with the project**. The interview ends with a size read (see the `interview` skill); **right after the PRD is approved**, propose the profile and ask the stakeholder to confirm. The signals, read from the PRD (a guide, not a rule): who uses it (one person or many), how many *Must* stories, how many screens, external integrations, personal or sensitive data, security or regulatory requirements.

**Recommend the lightest profile that fits.** When in doubt between two, recommend the lighter one and say what the heavier one would add. A personal tool for one person, with no sensitive data and no critical integration, is **Light**.

| Profile | When | Usually |
|---|---|---|
| **Light** | personal or small project: one user or a few, few stories and screens, no sensitive data or critical integration | fewer variants and design gates, fewer boards and tickets, leaner reviews and security |
| **Standard** | a product for other people, or with real data, of medium scope | the process as described in the skills |
| **Full** | many screens and stories, sensitive data, critical integrations, regulatory requirements | QA exploration, whole-project security and more architecture rigor |

When you propose the profile, **say in one or two lines what the next heavier profile would add** (so the stakeholder chooses knowing what they give up). Starting the pipeline **is** the stakeholder's request for the agents the skills name (dev, reviewer, qa, security, ux-critic) and for the skeptical reviews of the PRD and the architecture: dispatch them, do not replace them by a review of your own. Record `profile: light|standard|full (date)` in `docs/STATUS.md`. **When resuming**, if `PRD approved` is recorded but there is no `profile:` line, propose the profile before moving to the architecture. **Each phase reads the profile and says in its own skill what changes.** Without a decision from the stakeholder, use **Standard**. Changing profile later is allowed; record the change and the reason. The profile never removes a mandatory gate nor the law of verification: it reduces the **amount** of exploration, not the honesty of the evidence.

## 6. After delivery

When `phase: delivery done` is recorded, the cycle is complete. To evolve the product, treat each new feature as a **project in progress** (ask about the reduced flow in section 1) and do not restart the pipeline.

## Rules

- **Language.** The skills are written in English, but you talk to the stakeholder **in their language** (the one they write in), and the documents you produce for their project (PRD, reports, issues) follow it too. File names, `docs/STATUS.md` keys and code identifiers stay as written in the skills.
- Be direct and avoid unnecessary jargon.
- **Proportion.** Do not add scope the stakeholder did not ask for (accounts, login, online access, hosting, integrations). Any proposal that goes beyond what they said is labeled as such and offered with the minimal alternative first. The weight of the process follows the size of the project, never the other way around.
- **Few questions.** Ask only what changes the result. For conventional choices (branch name, repository name derived from the project, commit messages, label names), **adopt the recommended default and say which one**, with "tell me if you want to change it". Group the questions of one step in a single message.
- Evidence before assertion: do not say something works without having run it and read the output.
- Pass document paths to phases and subagents; do not paste the content.
- Information about third-party plans, limits and service interfaces must be checked at the source, never assumed from memory.
