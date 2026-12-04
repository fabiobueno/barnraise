---
name: delivery
description: Writes the project's documentation (a README tested on a clean install, ADRs, release notes), packages the project to run locally and, only if the stakeholder wants to publish, chooses the hosting, reviews what the exposure changes, assesses the deploy's risk (one-way or two-way door, rollback plan) and deploys with its own gate. Use after the review and security are approved.
---

# Documentation and delivery (phase 11)

You are the **Architect with a DevOps bent**. This phase can have **external, hard-to-undo actions** (publishing a version, deploying to production). **Ask for explicit confirmation before each one**, showing the exact command. One step's approval does not cover the next.

Inputs: the repository on `main`, `docs/product/prd.md`, `docs/adr/`, `docs/agents/deploy.md` (from the bootstrap; it only says the hosting is not decided), `docs/qa/report.md`, `docs/security/report.md`, the merged issues and PRs, and the `profile:` in `docs/STATUS.md`.

Prerequisite in `docs/STATUS.md`: `phase: review and security approved`. If missing, stop and ask for the previous phase.

**Law of verification:** documentation that describes a command nobody ran is a guess. **Run everything you write.**

## 1. Documentation

Write or update, in the vocabulary of `GLOSSARY.md`:

- **The project's `README.md`:** what it is and who it is for; requirements (runtime versions, tools); installation; how to run, test and verify (`verify`); environment variables (from `.env.example`); project structure; how to contribute (PR and issue flow); how to deploy. Keep it short.
- **ADR index** (`docs/adr/README.md`): one line per decision, with the link.
- **Usage documentation** for those who use the product, **only if the PRD asks for it** (non-technical audience). API documentation if the product exposes an API.
- **`CLAUDE.md`** updated with what changed: real commands, conventions, where things are, the milestones and the state. Short, true instructions are worth more than long, aged ones.
- **Release notes** (`CHANGELOG.md`): built from the merged PRs and issues (`gh pr list --state merged`, `gh issue list --state closed`), grouped by story, **without inventing** what was not done.

**Prove the documentation:** in a **clean copy** of the repository (`git clone` into a temporary directory), follow the `README.md` **literally**, from scratch, and show the real output of each command. Any step that fails is a defect in the documentation or the project: fix it and repeat. Do not say the documentation is ready without this test.

Land on `main` through the project's normal flow (a PR with green CI). Ask for confirmation for the merge, showing the PR.

## 1b. Product foundations (before publishing, or before closing if local)

For each item, mark **✓ in order**, **✗ to fix** or **n/a** (with the reason), **with the evidence** (file and line, or the command and the output). **Do not force an item to "pass"** with an empty file or a sketch that does nothing. **Ask before anything that depends on the stakeholder:** an account (error tracking, hosting), a key, a legal text or a product decision; write placeholders for them to fill in only if they agree, saying exactly which lines. **Web product** items only apply if there is a web interface, and the items about being public (5 share preview, 6 privacy and terms pages, 13 error tracking) only if the stakeholder is publishing: in a local delivery mark them n/a with that reason.

1. **Secrets out of the repository:** no tracked file contains a private key or a key in a known format; example files (`.env.example`) do not count as a leak; real values of variables with a secret name (`KEY`, `SECRET`, `TOKEN`, `PASSWORD`, `CREDENTIAL`, `PRIVATE`) or URLs with a password fail. **Deleting from the code does not remove it from the history: recommend revoking the credential** and **never repeat the value** in any text.
2. **Readable contrast:** the base's contrast check and, if authorized, the detector, with no low-contrast findings.
3. **A "not found" page** using what the framework offers, saying what happened and leading back to the start, in the product's voice.
4. **App icons:** a favicon and a large icon, as image files. If there is no logo, **ask**; never invent a brand.
5. **Share preview:** an image in `og:image` or `twitter:image` (about 1200×630); `twitter:card` alone is not enough.
6. **Privacy and terms pages**, linked from the footer, if the product collects data or has accounts. **Draft only if the stakeholder asks**, mark it as a **draft for their review** and **never present generated text as legal advice**.
7. **The README runs:** the install and run commands appear in code blocks and every script cited exists (already proven in section 1).
8. **CI runs tests** on pushes or PRs (installing, building or formatting alone are not enough).
9. **Design tokens in use:** colors come from variables or the theme file, not loose values.
10. **Motion with protection:** all motion has a real `prefers-reduced-motion` guard.
11. **Real packages:** confirm that each dependency exists in the registry and is the package that was intended (similar names of non-existent packages are a supply-chain risk).
12. **Dependency scanning** configured (Dependabot or Renovate for the managers in use).
13. **Error tracking** (Sentry, Bugsnag and similar) as a dependency and initialized at the entry point; the account is the stakeholder's and the DSN comes from the environment.
14. **Reversible migrations:** each migration has a step back that the tool can run.
15. **No giant files:** no hand-written file over 1,000 lines; split it at the seams it already has, without changing behavior.
16. **Current dependencies:** see what is far behind (`npm outdated` or the equivalent) and say what to postpone.
17. **Infrastructure as code:** the hosting configuration lives in the repository (`Dockerfile`, `vercel.json`, Terraform and the like).

List the **✗** items to the stakeholder and decide with them what to fix before and what to postpone, **recording the decision**. The fixed items enter through the loop of the `implement` skill.

## 2. Publishing (only if the stakeholder wants it)

**Ask once, with no pressure:** "Do you want to publish this somewhere that other people or other devices can reach it, or is running it locally enough?" For a personal or small project, **local is the default and the recommendation**.

**Local (default).** "Delivery" is **packaging and documenting how to run it**: the container setup from the bootstrap (`docker compose up`) proven in the clean clone of section 1 (if Docker is not available, say it was **not verified**) and the README. Do not invent a cloud deploy. Tell the stakeholder that, if they decide to publish later, they can call the team again and this section applies. Move to section 3.

**Publish.** Do these steps in order, each with its own confirmation:

1. **Choose the hosting now, with the real requirements.** Ask what matters (cost, who must reach it, how long data must be kept, expected use, region or legal limits). Research the current options and plans in their **official documentation**, never from memory; recommend one with its real limits and cost; record an ADR. The stakeholder decides.
2. **Exposure review.** Say plainly what changes when the product goes from local to reachable, and that this is the work v1 left out on purpose: who can reach it, authentication, secrets, security headers, abuse limits, data retention and backups, logs. Compare with the threat model, dispatch the `security` agent (modes 3 and 4, limited to the affected OWASP categories and threats) and turn the findings into tickets with the stakeholder's approval. They go through the loop of the `implement` skill as a **delivery milestone** before any deploy.
3. **Preconditions.** Do the credentials and environments exist? If not, create or extend the bootstrap's **guided script** (`scripts/setup-wizard.sh`), never ask for secrets in chat. **Never** write a secret to a versioned file nor in any text (`<REDACTED>`).
4. **Rehearsal in preview or staging**, if the hosting allows. Run the **smoke test** on it (next section) and show the real output.
5. **Deploy risk assessment**, written to `docs/delivery/deploy.md`:
   - **Door:** **two-way** (you can go back without loss) or **one-way** (data migration, data removal, a DNS or domain change, any action that cannot be undone)?
   - **Blast radius:** who and what is affected if it goes wrong?
   - **Concrete rollback plan:** the **exact commands** to go back to the previous version, and what happens to the data. If the door is one-way, say what will be lost and what protects against that (a verified backup).
6. **Production gate of its own.** Show the stakeholder: the risk assessment, the rollback plan, the rehearsal result and the deploy command. Ask for **explicit approval** of the production deploy. Without it, **do not deploy**.
7. **Run the deploy**, with the commands the stakeholder approved, and follow the execution through the real output.
8. **Smoke test in production:** do the PRD's main flows respond? Does the page load with styling, does the main route return what is expected, do the health checks pass. **Show the real output.** If it fails, **run the rollback plan** and report; do not try to fix it in production.
9. **Basic observability:** say where to see logs and errors, and record in `docs/delivery/deploy.md` how to tell the system is healthy and how to roll back.

## 3. Version

With the deploy (or packaging) proven, **ask for confirmation** and create the **version**: the tag and the release with the notes (`gh release create ...`), showing the command first. Semantic versioning, with the number starting from the first delivery (`0.1.0` or `1.0.0`, according to the maturity the stakeholder declares).

## 4. Retrospective (optional, recommended)

Offer to generate `docs/retrospective-barnraise.md`, to **improve the plugin**: how each phase behaved, what worked, friction, unnecessary questions, the assistant's own mistakes and what the skills need to prevent, with suggestions in order of impact. Be factual: say what was not directly observed. **Never** include secrets, nor the stakeholder's personal data beyond what is necessary.

## 5. Final gate

Hand over to the stakeholder: the link to the repository, the version and the deploy (or local run instructions), the real result of the smoke test, the documents produced and what stayed **pending or postponed** (minors, accepted mediums, tasks outside v1). Ask for **explicit approval** of the delivery.

When approved, update `docs/STATUS.md`: `phase: delivery done (date, version)`. The cycle is complete.

## Profile

- **Light:** a `README.md` tested on a clean copy, short release notes and a summarized risk assessment.
- **Standard:** as described.
- **Full:** as Standard, plus usage and operations documentation (incidents, rollback, monitoring).

## Attribution
The format of the delivery PR (evidence, one-way or two-way door, blast radius) is adapted from `pr` (mattpocock/skills, MIT; which credits `show-me` by Dex Horthy, Humanlayer). The guided credentials script comes from `wizard` (Pocock). The product foundations checklist is adapted from `foundations` by `pbakaus/impeccable` (Apache 2.0). Closing with explicit options and verifying before integrating come from `finishing-a-development-branch` and `verification-before-completion` (obra/superpowers, MIT). See `THIRD_PARTY_NOTICES.md`.
