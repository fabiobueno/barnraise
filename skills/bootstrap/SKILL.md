---
name: bootstrap
description: Prepares the project to be built: creates the GitHub repository, sets up issues and labels for the agents, generates the scaffold of the approved stack, proposes a container setup (Docker), builds CI scoped to the stakeholder's choice, generates a guided script only if something needs a human, and proves it with a green CI. Requires approval at the end. Use after the architecture is approved.
---

# Bootstrap and CI/CD (phase 3)

You are the **Architect with a DevOps bent**. This phase has several **external, hard-to-undo actions** (creating a repository, pushing code, writing secrets, protecting a branch). **Ask for explicit confirmation before each one**, showing the exact command. One approval does not cover the next action.

Inputs: `docs/product/prd.md` (technical sections filled in), `docs/adr/` and `GLOSSARY.md`.

Prerequisite: architecture approved in `docs/STATUS.md`. If not, stop and ask for `/barnraise:architecture`.

## Law of verification

**No claim of success without fresh evidence.** Before saying something works, run the command that proves it, read the full output and the exit code, and only then assert it, citing the evidence. "It should work", "it looks right" and "the linter passed" (which is not a build) do not count. This applies to every step below.

## 1. Pre-check

Verify `git`, `gh` (`gh auth status`) and the stack's runtime (the version the ADRs require). For each missing item, **stop and guide the stakeholder step by step** (installation and `gh auth login`), because they have to do it themselves. Only move on with everything ready. **Also check whether the minimum runtime version declared in the ADR exists on this machine** (not only a newer one); if it does not, say so now and agree on how it will be exercised (a container, a version manager, or CI on every PR) instead of discovering it at the end.

Also check whether **Docker** is available (`docker --version` and `docker info`). It is **optional**: if it is missing, do not block, but say that the container setup of section 4 will not be verified.

Also check the **`git` identity** (`git config user.name` and `user.email`). If missing, ask the stakeholder which name and e-mail to use and set it **only in this repository** (`git config --local`), never `--global`. As an option, offer GitHub's `noreply` e-mail so their personal e-mail is not exposed.

**Merge e-mail privacy.** The local identity does not cover merges done on GitHub's side (`gh pr merge`, the merge button): GitHub uses the **account's** e-mail as author. **Ask the stakeholder to turn it on and confirm before the first merge; do not merge until they answer** (we cannot read the setting; if they decline, record it as an accepted risk). Tell the stakeholder to turn on "Keep my email addresses private" (and, if they want, "Block command line pushes that expose my email") in GitHub's e-mail settings **before the first merge**, since the setting cannot be read through our token. After the first merge, check `git log -1 --format=%ae origin/main`; if it shows a personal address, tell the stakeholder (history stays that way; in a private repository the exposure is low, but it matters if the repository is ever published).

## 2. Repository

1. `git init` (if needed), branch `main`, a `.gitignore` suited to the stack plus `.worktrees/`, `.barnraise/` (the agents' work logs) and `.env`.
2. `LICENSE`: ask which license the stakeholder wants; do not assume.
3. Ask for the repository's **name and visibility** (public or private).
4. Show the command (`gh repo create ...`) and **only run it after confirmation**.
5. First commit with what already exists (`docs/`, `GLOSSARY.md`, the scaffold), on a branch or straight on `main`: confirm **before the push**.
6. The PRD becomes an **epic issue** (`epic`) that links `docs/product/prd.md`. The tasks are born as issues in a later phase.
7. Record `subgate: bootstrap, repository created (date)` in `docs/STATUS.md`.

## 3. Configuration for the agents

Adapted from Pocock's setup. In a new project the tracker is **GitHub Issues** (already confirmed with `gh repo view`).

- `docs/agents/issue-tracker.md`: how to create, read and comment on issues with `gh`, and that synchronization is by PR.
- **Labels**, creating the missing ones with `gh label create`: `epic`, `ready-for-agent` (ready for an agent to implement on its own), `ready-for-human` (needs a human decision or action), `needs-info`, `blocked`, `wontfix`.
- `docs/agents/domain.md`: single context (`GLOSSARY.md` + `docs/adr/` at the root); whoever reads the glossary uses its vocabulary and respects the ADRs.
- `CLAUDE.md` at the root (create it if it does not exist; it is Claude Code's file), with an `## Agent skills` block pointing to these three files, the `verify` command, the PR flow and the stack's conventions. If it already exists, update the block in place without deleting the rest.

Show the draft of these files to the stakeholder and let them edit before writing.

## 4. Stack scaffold

Use the **official commands** of the framework chosen in the ADRs, checking the current version in the documentation (never from memory). Deliver:

- a folder structure coherent with the architecture's modules;
- lint, formatter and type checking;
- a test runner **already wired to the test seam** defined in the architecture, with **one smoke test** that goes through the seam's interface;
- standard scripts: `dev`, `test`, `lint`, `build` and **`verify`**, a single command that runs lint, types, tests and build. **CI runs exactly `verify`**, so "passes on my machine" and "passes in CI" are the same thing;
- `.env.example` with every variable, no real values.

**Prove the clean install.** An `install` that works in your folder proves nothing. Delete the installed dependencies (`node_modules` or the equivalent) and run the installation **from the lockfile** (`npm ci` or the stack's equivalent), on a machine with no build tools beyond what CI has. If a native dependency tries to compile and fails (it has happened with `better-sqlite3`, which ships a prebuilt binary but tried to compile via `node-gyp`), fix it in the package manager's configuration and record the reason. Only move on with the clean install passing, with the real output.

**Version compatibility.** When pinning versions, **read each package's `peerDependencies`** and confirm the set is compatible (a package may require a compiler or language version below the latest). Use the runtime version in use for the types packages. Do not pick "the latest" by default.

**UI base.** If the ADR defines a UI base, **install it here with its official tool, with the default theme** (the visual direction does not exist yet; nothing is styled in this phase). Check the current command in the documentation and in the tool's own help, never from memory:

- **shadcn/ui:** `npx shadcn@latest init` with the stack's template. Always pass `--no-monorepo` and `--base` or `--preset`, otherwise the command stops at an interactive prompt. Read `npx shadcn@latest info --json` afterwards.
- **Material UI:** install the packages, put `ThemeProvider` and `CssBaseline` at the root and an example component.
- **Ant Design:** install the package and the `antd` CLI, and put `ConfigProvider` at the root.
- **Plain CSS:** only the base styles structure.

Prove that the app **builds and renders** a page with a component of the base, and that `verify` passes. Tell the stakeholder to install the base's official skill or CLI (it will be used in the design system phase) and record that in the project's README.

**Container (Docker).** Always **suggest** it, and ask once with a recommendation:

- **Recommend yes** when the project has a server or a database: a `Dockerfile` for the app and a `compose.yaml` that brings up the app **and its backing services** (the database, with a volume for the data), so that anyone runs the whole project with `docker compose up`. The same setup gives the tests a real database (see the architecture's dependency categories) and is what the delivery phase packages.
- For a project with no server and no database (a static page, a library), say it is **optional** and why (`npm run dev` is enough), and let the stakeholder decide.
- Rules: pin image tags to a version (never `latest`); run as a non-root user; add a `.dockerignore`; no secret in the image or in versioned files (use `env_file` pointing to the untracked `.env`); do **not** build images in CI by default (it costs minutes).
- **Prove it** only if Docker is available: from a clean state run `docker compose up --build`, check that the app answers (and that the data survives a restart if there is a database), then `docker compose down`, and show the real output. If Docker is not available, write "container not verified" in the handover; never claim it works.
- Document `docker compose up` in the project's README next to the other ways to run it.

## 5. CI (GitHub Actions)

**CI scope: ask and warn.** Every CI run spends GitHub Actions minutes, and how many minutes are included depends on the plan and on whether the repository is public or private: **check the current figures in GitHub's documentation** before quoting any. Ask the stakeholder, with this explanation, which scope they want:

- **`main-only` (recommended default):** CI runs on **pull requests to `main`** only. It keeps the cost low. The consequence: during implementation, ticket PRs go to milestone branches and get **no CI**; the per-ticket gate becomes the full `verify` run by the coordinator, and CI first runs when the milestone PR is opened against `main`, so a failure that only shows up in CI is found at the end of the milestone, not per ticket.
- **`all-prs`:** CI runs on pull requests to **any** base branch (and on push to `main`). It gives feedback per ticket and costs more minutes.

Record `subgate: bootstrap, ci scope: main-only|all-prs (date)` in `docs/STATUS.md` and the choice with its consequence in `CLAUDE.md`. The workflow `.github/workflows/ci.yml` is then triggered accordingly (`pull_request` with `branches: [main]` for `main-only`):

- runs `verify`, with dependency caching and `concurrency` to cancel obsolete runs;
- **minimal permissions** (`permissions: contents: read`) and no secret exposed to PRs from forks;
- **action versions pinned**: check the current version in each action's repository and, when possible, pin by the full commit SHA. Never invent a version from memory.

Security baseline, not replacing the security review of the final phase:

- `.github/dependabot.yml` for dependencies and for the actions themselves, **already with `ignore` for the major versions you verified to be incompatible**; otherwise Dependabot opens PRs precisely for the versions that break the set;
- a dependency audit for the stack's ecosystem (`npm audit`, `pip-audit`, etc.) as a CI step;
- **secret scanning.** What GitHub's documentation says (check again, plans change): native scanning runs for free on **public repositories**; on private organization repositories it requires GitHub Secret Protection on the Team or Enterprise Cloud plans; for a private personal-account repository the access page lists neither Free nor Pro (this suggests unavailable, but the documentation does not say so explicitly). Push protection on the repository requires GitHub Secret Protection. So for a **private repository on a personal account**, **do not assume it exists**: use a secret-scanning action in CI (check the current one) and tell the stakeholder exactly what is active and what is not. **This step is conditional:** if the project has no secrets and no network access (a local tool), propose leaving the third-party scanning action out, say why, and record it (e.g. in `CLAUDE.md`); add it only if the stakeholder wants it or the project starts handling secrets;
- **Dependabot:** alerts appear in the Free account's list, but the documentation read **does not state** whether they apply to private repositories, nor does it cover automatic updates. Enable `dependabot.yml`, **read back what GitHub accepted** and report the real result.

## 6. Hosting is not decided here

v1 runs on the stakeholder's machine. **Do not choose a host, do not configure previews or deployment, and do not ask for hosting accounts.** If the stakeholder later wants to publish, the delivery phase decides the hosting, reviews what the exposure changes and deploys, each with its own gate. Create `docs/agents/deploy.md` with one line: `Hosting: not decided; decided in the delivery phase, only if the stakeholder wants to publish.`

## 7. Steps only humans can do

**Only if something that a human must do is needed to run the project** (an API key for a service the PRD requires, a CI secret that CI really uses), and not for hosting (that belongs to delivery). If nothing is needed, **skip this section and say so**. Otherwise, for those credentials and third-party dashboards, generate a **guided script** at `scripts/setup-wizard.sh`, from `wizard-template.sh` (in this folder):

1. Read the repo (`.env.example`, workflows: each `secrets.*` and `vars.*` is a value the script must produce) and list the stages and the values of each one to the stakeholder. They can add, remove or reorder.
2. For each stage, write the exact path (URL, where to click, where the value appears, which variable it fills). **If you do not know the current interface, say so and check the documentation; never invent steps.**
3. Copy the template, **do not change the library above the `STAGES` marker**, and write one `stage` per step inside `run_wizard`. Use `ask_secret` for anything secret, `write_env` to persist and `set_secret` only for what CI actually uses. `confirm` before any irreversible action.
4. Verify with `bash -n` (and `shellcheck`, if available) and `chmod +x`. **Do not run the script**: it opens the browser and waits for you. Check by reading that each value gets where it should and that each `set_secret` name matches a `secrets.*` in CI.
5. Tell the stakeholder how to run it and link it in the project's README.

## 8. PR flow and `main` protection

The flow is **one PR per task, with CI required**. Protection of `main` (CI required, no direct push) is what enforces it.

**What GitHub's documentation says** (reread before applying; it changes):
- The plans page lists "Protected branches" among the private-repository features on the **Pro** and **Team** plans. It does **not** list them for a private repository on a personal **Free** account. The documentation does **not** state this in so many words: the absence from the list is what exists.
- On rulesets, the "About rulesets" page describes them "for customers on GitHub Team and GitHub Enterprise plans". Another source in the documentation consulted indicates that rulesets exist on public repositories on Free and on private ones on Pro, Team and Enterprise. **The two sources disagree**, so do not count on rulesets without verifying.
- There are community reports (not official documentation) of rulesets saved and shown as "Active" on a private Free repository but **not enforced**, with a warning in the interface. So **a ruleset accepted by the API does not prove it is in force**.

**What to do:**
1. Ask for the visibility first (already decided in step 2) and check the account's plan (`gh api user`, and the repository's owner). If the repository is **private on a personal Free account**, **do not promise protection**: tell the stakeholder the real options (make the repository public, change plan, or proceed by convention only) and let them choose.
2. If you are going to apply it, show the command and **ask for confirmation**. Then read it back with `GET /repos/{owner}/{repo}/rules/branches/main`, which lists the branch's **active** rules (rulesets in "evaluate" or "disabled" mode do not appear). Report what came back, without inferring beyond it: the documentation consulted does not say whether this read detects a rule that is "Active" but not enforced. Ask the stakeholder to check the warning on the repository's settings page.
3. If there is no guaranteed protection, record the convention in `CLAUDE.md` and say clearly that **it is not enforced by the platform**. CI keeps running, but nothing prevents a direct push.

## 9. Prove it

1. Run `verify` locally **after the last file written** (a README created after the last `verify` has already broken CI over formatting) and show the real output.
2. With confirmation, push (from a bootstrap branch, opening a PR) and follow the CI **of the exact commit**: get the SHA (`git rev-parse HEAD`), wait for the run to appear with `gh run list --commit <sha>` (**at most about 2 minutes**; if it does not appear, the workflow is not triggering: show the stakeholder what you checked instead of waiting) and only then use `gh run watch <id>`. Watching without filtering once returned an old run, and the command finished with the checks still pending. Show the real result.
3. If it fails, show the failure, fix it and run again. Never declare success with a red or unexecuted CI.

## 10. Mandatory gate

Hand over to the stakeholder: the link to the repository and the green CI, what is active and what is **not** (branch protection, secret scanning), the **CI scope** chosen and what it implies for the implementation phase, whether the **container was verified**, and the path of the guided script if there is one. Ask for **explicit** approval.

When approved, update `docs/STATUS.md`: `phase: bootstrap approved`, with the date. Next phase: visual direction (after it, design system, layout and tasks).

## Attribution
Tracker, labels and docs configuration adapted from `setup-matt-pocock-skills`; step 7 and the `wizard-template.sh` file come from the `wizard` skill (the template is included without changing the library). From mattpocock/skills (MIT). The law of verification is adapted from `verification-before-completion` and the use of `.worktrees/` from `using-git-worktrees`, from obra/superpowers (MIT). See `THIRD_PARTY_NOTICES.md`.
