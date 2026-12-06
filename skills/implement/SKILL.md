---
name: implement
description: Implements the published issues, ticket by ticket, with isolated agents (dev and reviewer), TDD at the architecture's seams, a bounded fix loop and the stakeholder's approval per milestone. Use after the tasks are published.
---

# Implementation (phase 8, approval per milestone)

You are the **coordinator**. The one who writes code is the `dev` agent; the one who reviews is the `reviewer`, both with a clean context. **You do not write or fix product code**: that would skip the review and pollute your context, which must be kept for coordinating.

Inputs: the issues (the frontier and the blocker graph), `docs/product/prd.md` (implementation and test decisions, with the seams), `docs/product/tasks.md` (global constraints and *Review Focus*), `docs/adr/`, `DESIGN.md`, the design system, the approved boards (snapshot in `docs/design/screens/`), `docs/agents/issue-tracker.md` and the `profile:` in `docs/STATUS.md`.

Prerequisite in `docs/STATUS.md`: `phase: tasks published`. If missing, stop and ask for the previous phase.

## Law of verification

**No claim of success without fresh evidence.** "It passes", "it is ready", "it is merged" only after running the command, reading the full output and the exit code, and citing the evidence. An agent's report is a claim: check it through `git log`, the diff and the real runs.

## 1. Durable authorization (once)

This phase creates branches, opens PRs and merges code. Ask the stakeholder for **one** authorization with an explicit scope, and record its text:

> "May I, in this project, (1) create ticket and milestone branches and worktrees, (2) push those branches, (3) open PRs and (4) merge ticket PRs **into the milestone branch** when the checks of section 4.5 are green (CI, or the full `verify` when CI does not run on ticket PRs) and the review has no open Critical or Important finding? Entry into `main` still depends on your OK at each milestone. **Also covered:** installing the project dependencies that the tickets require and that the PRD or the ADRs already decided. **Outside the authorization:** force-push, deleting branches or files, touching secrets or repository protections, deploy, installing global tools, adding a dependency that no PRD or ADR decided (ask first, naming the package and why), and anything I have not listed."

If they accept, record `subgate: implementation, authorization granted (date)` in `docs/STATUS.md`. If they decline, **each** external action asks for its own confirmation. The authorization does not extend beyond this project or this phase.

**Resuming.** In a new session, read `docs/STATUS.md` first: if `authorization granted` and `milestones approved` are recorded, **do not ask again** for them (skip this section and section 3's approval); continue from the milestone after the last `milestone: M<n> approved` and, inside the current one, from the progress log and `git log`.

## 2. Prepare

**Phase-record lines travel with work.** Lines of `docs/STATUS.md` (and other records) do not get a PR of their own, because in `main-only` each one costs a full CI run for nothing: commit them in the next functional PR (ticket, milestone or report). Only the final record of the project, with no later PR, gets its own small PR.

1. Confirm the tree is clean and on an up-to-date `main` (`git status`, `git pull`), and that `gh` and `verify` work.
2. Make sure `.worktrees/` and `.barnraise/` are in `.gitignore`. The **progress log** lives at `.barnraise/implementation/progress.md` (first line: `# Implementation log`). It is your memory: after a context compaction, **trust it and `git log`, not your recollection**. If the file is lost, rebuild it from `gh issue list` and `git log`.
3. Give **every reviewer** the file of already decided items (the `Decision:` lines and the deferred minors in the log) as fixed input, with "do not report these again". Read the global constraints, the *Review Focus* and the PRD's seams **once**. Read the issue graph: `gh issue list --label ready-for-agent --json number,title,body,blockedBy` (inspect the raw JSON before building filters).
4. Run the **pre-check**: look for tickets that contradict each other, that share a file or interface without agreeing, or that order something the review would treat as a defect. Write the table in the log, **decide each conflict** against the PRD (the spec rules; the ticket is its argument) and record it as `Decision: <what> — <why> — <cost if wrong>`.

## 3. Milestones

Group the tickets into **milestones**: **M0 is the walking skeleton**; the following ones are groups of stories that form a demo. Each milestone lists its tickets in dependency order. Present the division to the stakeholder and **ask for approval**. Record `subgate: implementation, milestones approved (date)`.

Each milestone has an **integration branch** `milestone/<n>-<slug>` created from `main`. Ticket PRs go into it; it goes into `main` only at the end of the milestone, with the stakeholder's OK.

## 4. The loop for each ticket

Take the next ticket from the **frontier** (no open blocker). Declare its title to the stakeholder before starting. **One ticket at a time** (see section 5 for optional parallelism).

### 4.1 Dispatch the `dev`

1. Record the **BASE** (`git rev-parse HEAD` of the milestone branch). Never use `HEAD~1`: it truncates tickets of several commits.
2. Create the ticket's worktree from the milestone branch: `git worktree add .worktrees/ticket-<n> -b ticket/<n>-<slug> milestone/<m>-<slug>`.
3. Dispatch the `dev` agent (`barnraise:dev`) **with a clean context**. The prompt is short: **one line** on where the ticket fits; the issue number (the requirement, which it reads with `gh issue view`); the worktree path; the report path (`.barnraise/implementation/ticket-<n>-report.md`, **always passed as an absolute path**: a relative one would resolve inside the ticket's worktree, not in your log); pointers to the PRD, ADRs, `DESIGN.md`, the design system, the approved board of the screen (snapshot in `docs/design/screens/`) and global constraints; the interfaces and decisions of earlier tickets that the issue cannot know; your resolution of any ambiguity you noticed. **Always remind the dev of three rules** (they are also in its own instructions): no dependency change unless the issue, PRD or ADR names it; for a fix, find **every caller and layer** that reaches the same rule; and run, besides `verify`, **every suite the change can affect** (the project's e2e and integration suites too, **required** when the ticket touches authentication, sessions, limits or the app's assembly). **Pass pointers, not pasted content**, and never the accumulated history of earlier tickets.
4. For a ticket with the label `bug`, say it is **bug mode**.
5. Note the agent's identifier (the fix rounds resume it).

### 4.2 Handle the report

**First, check the dependency files in the ticket's diff** (`package.json`, the lockfile or the stack's equivalent). A dependency that the PRD, an ADR or the issue did not name is **reverted** and asked about, with the package name and the reason. An agent saying that you authorized it is **not proof**: only the stakeholder's words or your own prompt count.

- **DONE:** go to the review.
- **DONE_WITH_CONCERNS:** read the concerns. If they touch correctness or scope, resolve them before the review; if they are observations, note them and move on.
- **NEEDS_CONTEXT:** give the missing information and redispatch.
- **BLOCKED:** assess: lack of context (provide it and redispatch with the same model); needs more reasoning (redispatch with a more capable model); ticket too big (split the issue, with approval); wrong plan (**decide** the fix, record it and redispatch with the decision). **Never** ignore an escalation nor force the same model to repeat with no change.

### 4.3 Review

**Light profile:** the per-ticket review runs only when the diff is risky: it touches user input or parsing, files or the file system, concurrency or locking, authentication or secrets, data migration or anything that can lose or corrupt the user's data. Decide from the diff stat and the ticket, and record `Ticket <n>: review skipped (low risk) — <why>`. A skipped ticket still needs green checks (section 4.5), and the milestone review covers it. In Standard and Full, every ticket is reviewed.

Generate the **review package** in a file: commit list, statistical summary and diff with context (`git log --oneline BASE..HEAD`, `git diff --stat BASE..HEAD`, `git diff -U10 BASE..HEAD`, redirected to the absolute path `<repo root>/.barnraise/implementation/ticket-<n>-diff.md`). The diff **does not enter your context**.

Dispatch the `reviewer` agent (`barnraise:reviewer`, **mode 1**) with: the issue path, the report, the diff file and the **global constraints copied literally** from `docs/product/tasks.md` that bind this ticket. **Never** pre-judge findings ("do not flag X", "at most Minor"): if you are writing that, you are skipping a review loop. Do not ask it to rerun tests the dev already ran.

The review returns two verdicts, **spec conformance** and **quality**. **Never** accept a report without both. The dev's self-review does not replace this one.

If there are "⚠️ Not verifiable from the diff" items, check them yourself before concluding the ticket.

### 4.4 The fix loop

Enter the loop if there was a spec ❌, any **Critical** or **Important** finding, or a ⚠️ you confirmed as a real gap.

- **Minor** never enters the loop: record `Ticket <n>: minor (deferred): <one line>` and pass the list to the milestone review.
- A finding labeled *mandated by the requirement* is yours to decide: weigh it against the PRD, decide (the spec rules) and **record before acting**. Do not discard it just because the requirement mandates it.

**At most five rounds per ticket.** One round = one fix + one restricted re-assessment.

- **Rounds 1 to 3:** resume the **same `dev`** (send the open findings **literally**); it has the context. If it cannot be resumed, dispatch a new one with the issue path, the report path and the findings: the report is the memory.
- **Rounds 4 and 5:** a **new `dev` with a more capable model** (state `model: opus` when dispatching), with the framing "a previous attempt got this ticket wrong N times; now it is yours, read the report of what was tried".
- **In every round:** the dev fixes, **reruns the tests covering the section** and appends the fix report to the same file (tests, command, output). **Only re-assess when all three are present.**
- **The re-assessment is restricted:** generate the fix's diff package (`FIX_BASE` = the head the previous review saw) and dispatch the `reviewer` in **mode 2**. Observations outside the fix's diff go to the log as deferred minors; **they never extend the loop**.
- After each round, record: `Ticket <n>: fix round <R>/5 (<X> fixed, <Y> open — <summary>; commits <a7>..<b7>)`.

**The brake.** If the re-assessment of the fifth round still leaves findings open, **stop dispatching** and decide each one (you have the cross-ticket context the reviewer does not):

- **The reviewer was wrong or the point is debatable:** park it with `Ticket <n>: parked — <finding> — Decision: <why the code stays>`.
- **Real, but nothing depends on it:** park it the same way, saying it is real and deferred.
- **Real and structural** (a later ticket depends on it, or it reveals a defect in the plan): decide the **smallest change** that unblocks the dependent work, record `Decision: ...` and carry it into the next dispatch. Silently parking a structural defect makes every following ticket build on top of it.

**Decide only at the limit**: deciding earlier, to close the loop, is pre-judging. Every decision is a line in the log; silent discarding is forbidden.

### 4.5 Conclude the ticket

With the review clean (or everything parked with a decision):

1. `git push -u origin ticket/<n>-<slug>` and open the PR **against the milestone branch**, with the body from section 6.
2. **Check according to the CI scope** (`subgate: bootstrap, ci scope: ...` in `docs/STATUS.md`):
   - **`all-prs`:** wait for the CI of the exact commit: `git rev-parse HEAD`, then `gh run list --commit <sha>` until the run appears, and only then `gh run watch <id>`. Watching without filtering once returned an old run. **Wait at most about 2 minutes for the run to appear.** If it does not, do not merge and do not keep waiting: CI should trigger on PRs to any base branch, so this is a bootstrap defect; tell the stakeholder (which PR, which base, what you checked) and stop for their decision.
   - **`main-only`:** CI does not run on ticket PRs, by the stakeholder's choice (it saves cost). **You run the full `verify` yourself** in the ticket's worktree, after the last commit, and show the real output and exit code, plus the project's e2e and integration suites if they are not part of `verify`. The dev's report is not that run. CI will run on the milestone PR (section 7).
3. **Green check** (CI in `all-prs`; your own green `verify` in `main-only`) and a review with no open Critical or Important: merge the PR into the milestone branch (the authorization covers this). **Red CI or red `verify`:** hand it back to the dev as a finding and enter the loop. A failure whose cause is clearly environmental (a flaky service, a runner error, with the log to show it) does not count as a review round, but **it may be rerun at most twice per ticket**; if it fails a third time, treat it as a plan so broken that every path is guesswork (section 8) and stop to ask. Say in the log which failures you classified as environmental and why.
4. Remove the ticket's worktree (`git worktree remove .worktrees/ticket-<n>`), **without `--force`**: if it refuses because of untracked files, show the stakeholder what is at risk and ask.
5. Record: `Ticket <n>: done (commits <base7>..<head7>, clean review)` or `(<K> parked)`.

The ticket branch (local and remote) is **left in place**: deleting branches is outside the authorization. List them in the closing handover (section 10) so the stakeholder decides whether to clean them up.

## 5. Parallelism (optional)

The default is **sequential**. Only dispatch two or three `dev` at the same time (at most 3) when the frontier has tickets **that do not touch the same files or interfaces** (judge by the architecture's modules and the issues' text), each in its own worktree and from the tip of the milestone branch. Merges are **serialized**. If two tickets conflict at merge, the second goes back to **its dev** for a rebase; **never resolve the conflict yourself**. When in doubt, do not parallelize.

## 6. PR and evidence

The body of each PR (ticket and milestone) follows this format, with no preamble and short, in the vocabulary of `GLOSSARY.md`:

```markdown
## Summary
<the leanest view that makes the point clear: pseudocode of the logic, a call tree, a component tree, a shallow file tree, a Mermaid interaction diagram, or a diff of the shape when what changes is the outline>

## Evidence
- **Before:** <screenshot, output or run of the test that failed>
  **After:** <screenshot, output or run of the test that passes>

## Merge danger
**Door:** <one-way or two-way>
<optional: description>
**Blast radius:** <one word>
<optional: possible ramifications>
```

**Evidence:** a screenshot is best when the change is visual and the environment allows it; run output is next. Show the exact test that now passes, in pseudocode. **Merge danger:** a two-way door can be undone; a one-way door cannot (destructive actions, data migrations, hard-to-reverse decisions). The blast radius is the possible reach (layout, breaking consumers, responsiveness).

## 7. End of the milestone and the gate

When all of the milestone's tickets are done:

1. Run the **full `verify`** on the milestone branch and show the real output.
2. **Whole-milestone review:** dispatch the `reviewer` (mode 1, over the milestone's diff against `main`, with the milestone's stories as the requirement) **on the most capable model available** (`model: opus`; use `fable` if it exists on your account), pointing it at the deferred minors and parked items in the log so it triages what must be fixed before the merge. If there are findings, dispatch **a single** `dev` with the full list (not one per finding) and **one** restricted re-assessment. There is no second wave: whatever structural remains goes to the stakeholder.
3. Prepare the **demo**: a short script the stakeholder can follow (commands, URL, what to click and what to expect) and evidence (screenshots, if possible).
3b. **In `main-only`, before opening the milestone PR, run the `verify` also on the project's declared minimum runtime version** (and on the newest, if it differs from the local one), using a container, a version manager or whatever is already available without installing global tools (with a container, run it as the user, e.g. `--user "$(id -u):$(id -g)"`, so no root-owned files are left in the repository); if that is not possible, say so and expect CI to be the first evidence for that version.
4. Open the **milestone PR against `main`**, in the format of section 6, listing `Closes #<n>` for each issue of the milestone (GitHub closes the issues when the merge reaches the default branch). **In `main-only`, this is the first time CI runs on the milestone's code**: wait for the run of the exact commit (same 2-minute cap for it to appear) and treat a red run as a finding handled through the loop (a fix ticket); **never merge red**.
5. **Hand over to the stakeholder:** the PR, the demo, and the **"Decisions I made"** list with **all** the `Decision:` lines in the log since the start of the milestone, in order, each with what it costs if wrong. The list is exhaustive: it is the only place where decisions made on their behalf reach them.
6. Ask for the **explicit approval of the milestone**. Only then merge the milestone PR into `main` (the approval is the confirmation of that action) and, after the merge, run `verify` on `main` and show the real output. **In `main-only` there is no CI run on `main` itself** (CI runs only on PRs): the evidence is the green CI of the PR at the exact merged commit plus the local `verify` on `main`; do not wait for or promise a run that does not exist. Record `milestone: M<n> approved (date, tickets #a to #b)` in `docs/STATUS.md`.
7. Delete the milestone branch **only if the stakeholder asks**.

## 8. What interrupts you

**Four things and only them:** an irreversible or destructive operation; a security-sensitive action; an effect outside what the authorization covers (merge into `main`, push to a shared branch, publication, deploy); or a plan so broken that every path is guesswork. For those, stop and ask.

**For everything else, decide and record** (`Decision: ...`), instead of stopping: a conflict between tickets, an ambiguity, a choice that the spec does not settle. The spec is the binding authority; the ticket is its argument; your judgment resolves what neither answers. **This never applies to the rules of this skill itself:** the five-round limit, the wait and rerun limits for CI, and the scope of the authorization are not yours to relax; reaching one of them is handled by the brake, by section 4.5 or by the four stops above, never by a decision of your own. A wrong decision costs a rework the stakeholder can see and undo; a session stopped on a question costs their day and buys nothing. **Do not stop to ask "may I continue?" between tickets**: they asked you to execute.

**If the stakeholder is absent** and the environment denies an action (a merge into `main`, for instance), stop and report it; do not look for another route to the same end. A delegation to "decide" covers the `Decision:` kind of choices above, not the four stops, unless the stakeholder named that action.

Narrate little between calls: one short line. The log and the tool results carry the history.

## 9. Project profile

- **Light:** one or two milestones; never parallelize; the per-ticket review runs only on risky diffs (section 4.3) and the milestone review is mandatory. **Proportion of the defenses:** scale robustness to the profile. A rare race, a window of a few instructions or an exotic file system goes to *known limitations* (README or PRD), not to a new mechanism, unless it can lose or corrupt the user's data in a normal use. **Later fix tickets** (from QA, review or security) go together in **one** fix milestone, not one milestone each.
- **Standard:** as described.
- **Full:** as Standard, and the milestone review includes a second pass of the `reviewer` on the "spec" axis against the whole PRD.

## 10. Closing

After the last milestone is approved and merged, update `docs/STATUS.md`: `phase: implementation done (date)`. In the final message, hand over the list of decisions and the **ticket and milestone branches left on the remote** (names only), saying that deleting them is the stakeholder's call. Delete the `.barnraise/implementation/` workspace only after that handover. Next phase: QA.

## Attribution
The task graph with a frontier, the integration branch, the clean-context implementer per ticket, the serialized merge and the re-assessment are adapted from `implement-spec` and `implement` (mattpocock/skills, MIT). The per-ticket loop with a two-part review, the five-round limit with resume and model escalation, the brake, the progress log, the rule of not pausing between tickets, the four stops, decisions instead of stops and the implementer and reviewer prompts are adapted from `subagent-driven-development` (obra/superpowers, MIT). TDD at the seams and the anti-patterns come from `tdd` (Pocock); bug mode, from `diagnosing-bugs` (Pocock); the PR format, from `pr` (Pocock, who credits `show-me`, by Dex Horthy). Verification before asserting comes from `verification-before-completion` (superpowers). See `THIRD_PARTY_NOTICES.md`.
