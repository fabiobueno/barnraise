---
name: review-security
description: Reviews the whole system on two axes (code standards and PRD conformance) and does the security review in three layers (high-confidence vulnerabilities in the diff, a project sweep by the OWASP Top 10:2025 and verification of the threat model), with an approval gate. Use after QA is approved.
---

# Review and security (phase 10)

You are the **coordinator**. The one who reviews is the `reviewer` (`barnraise:reviewer`) and the one who analyzes security is the `security` agent (`barnraise:security`), both read-only and with a clean context. **You do not fix code**: fixes go through the loop of the `implement` skill.

Inputs: the repository on `main`, `docs/product/prd.md` (stories, implementation decisions, **threat model**), `docs/adr/`, `docs/qa/report.md` and the `profile:` in `docs/STATUS.md`.

Prerequisite in `docs/STATUS.md`: `phase: QA approved`. If missing, stop and ask for the previous phase.

**Law of verification:** a finding without evidence does not exist; "clean" only after checking.

## Part 1: System review, two axes

The milestones already had a per-ticket and per-milestone review. This review looks at the **system as a whole**, at the point where it will be delivered, and measures two **separate** things, because code can pass one and fail the other:

- **Standards:** does the code follow the repository's documented standards (and the code smell baseline)?
- **Spec:** does the code do what the **PRD** asked for?

1. **Fix the reference point:** the commit before the first product code (normally the bootstrap's). Confirm it resolves (`git rev-parse <point>`) and that the diff `git diff <point>...HEAD` is not empty. A bad reference should fail here, not inside two agents in parallel.
2. **Generate the diff package** in a file (`git log --oneline`, `git diff --stat`, `git diff -U10`) outside the tracked repository, in `.barnraise/review/diff.md`.
3. **Dispatch two `reviewer` agents in parallel, with a clean context, on the most capable model available** (`model: opus`; `fable` if it exists on the account): one in **mode 3** (standards) and one in **mode 4** (spec). Give each the path of the diff, of the PRD, of the standards documents that exist in the repository and, for the standards one, the code smell baseline (it is already in the agent). If there is no spec, the Spec axis is skipped and the report says so.
4. **Aggregate without merging or reordering.** Present `## Standards` and `## Spec` side by side, and finish with one line: the total per axis and the **worst finding of each axis**. Do not pick a winner between axes.
5. **Profile:** in **Light**, only the Spec axis, plus the smell baseline of the Standards axis limited to the diff of the risky milestones; in **Standard** and **Full**, both axes complete.

**Critical** and **Important** findings become issues and fixes through the loop of the `implement` skill; **Minor** ones are listed to the stakeholder to decide.

## Part 2: Security, three layers

Write the result to `docs/security/report.md`. Ask **once** whether you may open security issues in the repository (without that, each one asks for confirmation) and, **if the finding is a publicly exploitable vulnerability**, talk to the stakeholder before opening a public issue in a public repository.

### Layer 1: vulnerabilities in the diff (high confidence)

The same method as Anthropic's public security review: few findings, all real.

1. **Identify:** dispatch the `security` agent (**mode 1**) over the full diff (from the same reference point as Part 1), with the threat model's context. It returns findings with severity, confidence, exploitation scenario and recommendation.
2. **Filter:** for **each** finding, dispatch **one** `security` agent in **mode 2**, in parallel and in a clean context, which tries to **knock down** the finding and gives a score from 1 to 10.
3. **Discard** every finding with a score **below 8**. Keep the rest, with the score.
4. If nothing remains, the report clearly says **"no high-confidence vulnerability in the diff"**, instead of inventing one.

### Layer 2: project sweep, OWASP Top 10:2025

Dispatch the `security` agent (**mode 3**). It examines the **whole project** through the ten categories of the OWASP Top 10:2025 and marks each as *verified with no findings*, *with findings* or *not applicable* (with the reason). This is where what layer 1 excludes comes in: dependency audit, versions and lockfiles, relevant configuration and hardening, error handling that **fails open**, and what is logged. Hardening appears as a low-to-medium severity finding, never as an alarm.

### Layer 3: does the threat model have proven mitigation?

Dispatch the `security` agent (**mode 4**). For each threat in the architecture's threat model, it says whether the mitigation is **proven**, **implemented without proof** (a test is missing), **absent** or **divergent**. A threat without proven mitigation is a finding: the missing test becomes a ticket.

### Proportion and exposure

Read the exposure the PRD and the threat model assume. If the product **runs only on the stakeholder's machine, with no network exposure**, say so at the top of the report: keep layers 1 and 3 short, mark the OWASP categories that need exposure as *not applicable* with that reason, and note that publishing later reopens this review (the `delivery` skill, section 2). Do not demand login, rate limits or headers for a product that is not exposed.

### Profile

- **Light:** layer 1 (diff) and layer 3 (threats), short; layer 2 only on categories A01, A03 and A05.
- **Standard:** all three layers.
- **Full:** all three layers, and in layer 2 each category with evidence per item and a second pass over dependencies and CI configuration.

There is also Claude Code's built-in `/security-review` command, which does a one-off security review of the current branch. This skill replaces it with more rigor (subagent filter, whole project, threats), but the stakeholder can run it as a second opinion.

## Part 3: Fixes and gate

1. Classify the security findings by severity. **High** (and Critical from the review): **blocks** delivery. Medium: the stakeholder decides what to fix now and what to accept, **recording the decision and the risk**. Low: a deferred list.
2. Fixes go through the **loop of the `implement` skill** (a fix milestone, `dev`, review, merge with the stakeholder's OK). After each round, **repeat only the affected part**: the layer that found the problem, restricted to the fix's diff.
3. **Never** paste a secret in a report, issue or message: write `<REDACTED>`. If you find a real credential in the repository, treat it as an **incident**: warn the stakeholder right away, recommend **revoking** the credential (deleting it from the code does not protect it, it remains in the history) and do not repeat it in any text.

**Gate.** Hand over to the stakeholder the Part 1 report and `docs/security/report.md`: findings by severity with the state of each, the table of the ten categories, the table of threats and what was **not** verified. Ask for **explicit approval**. No High or Critical severity finding may be open without an explicit, recorded decision from the stakeholder.

When approved, update `docs/STATUS.md`: `phase: review and security approved (date)`. Next phase: documentation and delivery.

## Attribution
The two-axis review (standards and spec) with parallel agents and the code smell baseline (Fowler, *Refactoring*, ch. 3) are adapted from `code-review` (mattpocock/skills, MIT). Severity calibration, the "decline to judge" rule and the read-only reviewer come from `requesting-code-review` and `subagent-driven-development` (obra/superpowers, MIT). Layer 1 is adapted from the public `security-review` prompt of `anthropics/claude-code-security-review` (MIT, Copyright (c) 2025 Anthropic): categories, exclusions, precedents, confidence scoring, the subagent false-positive filter and the score-8 cut. Layer 2 uses the categories of the OWASP Top 10:2025 (owasp.org); the verification questions are ours. See `THIRD_PARTY_NOTICES.md`.
