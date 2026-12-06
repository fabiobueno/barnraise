---
name: qa
description: Verifies the implemented system against the PRD's acceptance criteria, story by story, with an independent QA agent; audits the tests, turns bugs into issues and requires the report to be approved. Use after the implementation is done.
---

# QA (phase 9)

You are the **QA coordinator**. The one who verifies is the `qa` agent (`barnraise:qa`), with a clean context and **independent** of whoever wrote the code. The one who fixes is the `dev`, through the loop of the `implement` skill.

Inputs: `docs/product/prd.md` (stories and acceptance criteria), `docs/product/tasks.md` (*Review Focus*), the approved boards (snapshot in `docs/design/screens/`), `docs/adr/` and the `profile:` in `docs/STATUS.md`.

Prerequisite in `docs/STATUS.md`: `phase: implementation done`. If missing, stop and ask for the previous phase.

**Law of verification:** no "it passed" claim without having run it and read the output.

## 1. Prepare

1. Confirm `main` is clean and up to date, and that `verify` passes. Show the real output.
2. Make sure the app starts **through the project's command** (or `docker compose up` if the project has the container setup), not a stray static server. If it depends on secrets or external services, **stop and guide the stakeholder** (and, for credentials, use the bootstrap's guided script).
3. Ask **once**: "May I open bug issues in the repository when QA finds defects?" Record the answer. Without permission, each issue asks for confirmation.

## 2. Dispatch `qa`

If the project has an interface in code, settle sections 2b (detector, and its authorization) and 2c (the audit, in Standard and Full) **before dispatching**, so the agent receives the detector's output path and the instruction to include the audit. Dispatch the `barnraise:qa` agent with a clean context. The prompt has **pointers** (PRD, tasks, ADRs, approved boards), the project's profile and the report path (`docs/qa/report.md`). Do not paste content.

The profile sets the depth:

- **Always include a pass "what happens when the environment refuses"** (no permission, full disk, missing or unreadable input), in every profile.
- **Light:** the acceptance matrix of each story (real behavior, happy path and the most likely error) and a smoke test of the main flow.
- **Standard:** the full matrix, the *Review Focus* cases, the audit of the tests (coupled to the implementation, tautological), the **red-green** verification of each regression test and, when there is an interface in code, the **technical UI audit** (section 2c).
- **Full:** everything in Standard (including the UI audit), plus **exploration** of edge cases (empty, huge, duplicated, special inputs; concurrency; failure of an external dependency), keyboard-only accessibility and responsiveness at widths 360, 768, 1024 and 1440 px, and a basic performance look at the main flow.

## 2b. Design detector (optional, on UI in code)

If the project has an interface in code, offer the objective check for "AI look" and interface quality with Impeccable's deterministic detector. **Load the `design-detector` skill** and follow it: the stakeholder's permission (it is third-party code run via `npx`), the diligence and the **pinned version**, the commands, the exit codes, how to read the result (**an empty result does not prove quality**) and what **not** to run. Point it at the component and page folders, from the project root, so it finds `DESIGN.md` and the stylesheets. Treat the findings as input to the report, with `file:line` and the false positives separated and justified; the real ones become bugs or tickets through the normal loop.

## 2c. Technical UI audit (Standard and Full, when there is an interface in code)

It is an audit **of the code**, not a design critique (the UX critique belongs to the layout): it measures what is verifiable in the implementation, **documents and does not fix**. Ask the `barnraise:qa` agent to do it, with the detector (section 2b), if authorized, as evidence. Score each dimension from **0 to 4** (0 = severe; 4 = excellent):

1. **Accessibility:** contrast (4.5:1 for text, 3:1 for large); motion (`prefers-reduced-motion` needs an **intentional** alternative that preserves the state change; a global shutdown that destroys useful feedback is a finding); ARIA roles, labels and states; visible focus, logical tab order and no keyboard traps; semantic HTML (headings, landmarks, `button` instead of `div`); alt text; forms (labels, error messages, required indication).
2. **Performance:** layout reads and writes in a loop; expensive animations (layout properties, unbounded blurs); images without lazy loading; overused `will-change`; bundle weight and unused dependencies; unnecessary renders.
3. **Theming:** hard-coded colors outside the tokens; a broken or low-contrast dark theme; tokens used inconsistently; values that do not change when switching themes.
4. **Responsiveness:** fixed widths that break on mobile; touch targets smaller than 44×44 px (WCAG 2.5.8's minimum is 24×24 px, except for spacing, equivalent control, inline text, browser styling or essential size exceptions); gestures that fail on touch (a drag that swallows scrolling, state stuck after an interruption); horizontal scrolling; layout that breaks with enlarged text; missing breakpoints. On pages that declare RTL direction, physical properties (`margin-left`) are a **sign to check the rendered result**, not a defect by themselves.
5. **Implementation integrity:** does the code express a coherent, **product-specific** system? Drift from the design system, repeated shortcuts, decorative or misleading content, a structure interchangeable with another product's. Separate the detector's deterministic findings from visual judgment and point out false positives. **Start the report with this verdict.**

Total **0 to 20**. Bands: 18 to 20 excellent (polish only); 14 to 17 good (address the weak dimensions); 10 to 13 acceptable (significant work); 6 to 9 poor (deep review); 0 to 5 critical. Mark each problem **P0** (blocks completing the task), **P1** (major difficulty or WCAG AA violation; fix before delivery), **P2** (annoyance with a workaround) or **P3** (polish); **few P3s**, so a long tail does not hide what matters. For each problem: location (component, file and line), category, impact, violated standard and recommendation. Include **systemic patterns** ("hard-coded colors in 15 components: tokens are missing") and **positive points**. **Say what produced each piece of evidence** (code read, emulated window, synthesized touch, which engine, real device) and what was **left untested**. Then the P0 and P1 problems enter the loop of the `implement` skill.

## 3. Handle the report

Read the report and **spot-check it** (rerun three or more verifications) before accepting it: a report is a claim. For each **bug**:

- **Critical or High:** open an issue with the label `bug` and `ready-for-agent` (`gh issue create`, with the confirmation from step 1), with steps to reproduce, expected and actual, severity and the affected story. Show the commands before creating.
- **Medium or Low:** list them to the stakeholder and let them decide what to fix now and what to postpone, **recording the decision**.

The bugs approved for fixing (and the detector's real findings, if it ran) enter the **loop of the `implement` skill** (a fix milestone, dev in **bug mode**, review and merge with the stakeholder's OK). After each round of fixes, `qa` **re-verifies** what was fixed and reruns the affected matrix.

## 4. Gate

Hand over to the stakeholder: the report, the summarized matrix (passed, failed, not verified), the bugs by severity with the state of each, what was **not** verified and why, and the recorded decisions. Ask for **explicit approval**. No Critical or High severity bug may be open without an explicit decision from the stakeholder.

When approved, update `docs/STATUS.md`: `phase: QA approved (date)`. Next phase: review and security.

## Attribution
The technical UI audit (five dimensions from 0 to 4, P0 to P3, integrity verdict) is adapted from `audit` by `pbakaus/impeccable` (Apache 2.0). The story-criterion matrix, the audit of test anti-patterns and the red-green proof come from `tdd` and `diagnosing-bugs` (mattpocock/skills, MIT) and from `test-driven-development` and `verification-before-completion` (obra/superpowers, MIT). QA's independence from the implementer follows the clean-context reviewers principle of `subagent-driven-development` (superpowers). See `THIRD_PARTY_NOTICES.md`.
