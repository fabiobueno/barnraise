<p align="center">
  <img src="assets/icon.svg" alt="barnraise: a timber-frame barn with its last rafter being lifted into place" width="160">
</p>

# barnraise

A software development team for greenfield projects, built from **skills** and **agents** for [Claude Code](https://claude.com/claude-code). You are the stakeholder: you ask, decide and approve. The team takes it from the idea to reviewed code.

The name comes from the *barn raising*: a community with different skills coming together to put up a barn in a day.

> **Status: v0.** The whole cycle is designed (from the interview to delivery), but it has not yet been exercised end to end. Expect rough edges and open issues.

## Prerequisites

1. **Claude Code** installed and authenticated.
2. **Git**.
3. **GitHub CLI (`gh`)**, installed and authenticated with `gh auth login`. Needed from the tasks phase on, which publishes issues.
4. **Node.js** (current version), used by the design system checks (`npx`).
5. **Linux, macOS or WSL**: the session-start hook is a `bash` script, so the plugin **does not work on plain Windows** (use WSL).
6. **Claude Design (mandatory).** The team draws visual directions and screens as boards in **Claude Design**, and publishes the design system there. This requires a Claude session **logged in to claude.ai** and the design feature available on your plan (availability by plan varies: check Anthropic's help center). Anyone using Claude Code with only an API key, Bedrock or Vertex **probably does not have access**. It is only needed for projects **with an interface**: projects without one (API, library, command-line tool) never use it. Without the feature, the team says so when it reaches the visual direction phase and stops there.
7. **Docker** (optional, recommended): the team suggests a container setup so the whole project runs with `docker compose up`. Without Docker the team still works and says that the container was not verified.
8. **The official skill or CLI of the chosen UI base** (shadcn, Material UI or Ant Design), which the team guides you to install once the base is defined.

## Installation

```
/plugin marketplace add fabiobueno/barnraise
/plugin install barnraise@barnraise-marketplace
```

To try it locally, from a project folder:

```
claude --plugin-dir /path/to/this/repo
```

## How it works

The pipeline is made for new projects. Interactive phases run in the conversation, because they need dialogue with you. Isolated phases (implementation, review) run in agents. Each phase writes a document to the repository and the next one reads it, so the context is versioned and resumable in another session (`docs/STATUS.md`).

**Language.** The skills and documentation are in English, but the team talks to you, and writes your project's documents, **in the language you write in**.

**How to start:** open Claude Code in a new project folder and describe the idea ("I want to build an app that ..."). A session-start hook tells the model the team is active, and the `/barnraise:squad` skill takes over: it announces the process, interviews you and follows the phases in order. If the session was already open when you installed the plugin, open a new one. Resuming a project is the same: `squad` reads `docs/STATUS.md` and continues from the next phase. For small fixes and questions the team does **not** step in, and you can say "skip the team" at any time.

There are **mandatory gates**: the team stops and waits for your approval before moving on.

**Local first, proportional to the project.** The team assumes your project runs on your own machine: it does not pick a host or add accounts, login or integrations you did not ask for, and anything that goes beyond what you said is flagged as extra scope. Publishing is an optional last step in the delivery phase, when the team chooses the hosting with you, reviews what the exposure changes and deploys with its own gate. The process also scales with the project: a personal tool is recommended the **Light** profile (fewer boards, tickets and reviews).

| # | Phase | Skill | State |
|---|---|---|---|
| - | Entry point and resume | `/barnraise:squad` | v0 |
| 0 | Interview about the idea | `/barnraise:interview` | v0 |
| 1 | PRD and stories, with a gate | `/barnraise:prd` | v0 |
| 2 | Architecture, stack and UI base, with a gate | `/barnraise:architecture` | v0 |
| 3 | Bootstrap, CI (scope of your choice) and container setup, with a gate | `/barnraise:bootstrap` | v0 |
| 4 | Visual direction (boards in Claude Design; produces `DESIGN.md`), with a gate | `/barnraise:visual-direction` | v0 |
| 5 | Design system on the chosen UI base, published to Claude, with a gate | `/barnraise:design-system` | v0 |
| 6 | Screen layout as boards in Claude Design, with two gates | `/barnraise:layout` | v0 |
| 7 | Tasks as GitHub issues, with a gate | `/barnraise:tasks` | v0 |
| 8 | Implementation by tickets, with approval per milestone | `/barnraise:implement` | v0 |
| 9 | QA against the acceptance criteria | `/barnraise:qa` | v0 |
| 10 | System review and security in three layers | `/barnraise:review-security` | v0 |
| 11 | Documentation, local packaging and, only if you want, publishing (deploy with its own gate) | `/barnraise:delivery` | v0 |
| - | **Import design**: screens created or changed in Claude Design become stories, tickets and code | `/barnraise:import-design` | v0 |

### Claude Design

The repository remains the **source of truth** (`DESIGN.md` and the design system in code). Claude Design is the **visual and review layer**: the stakeholder compares directions and screens side by side, comments directly on the boards and can generate new ideas there; the team saves a **snapshot** of the boards in `docs/design/screens/` and implements from it, with the code's components. The design system published to Claude is a **derived copy** of the code, so the boards use the same components. The artifacts are **private** to the account of whoever creates them until that person shares them.

### Agents

Implementation and verifications run in **isolated agents**, each with a clean context, restricted tools and its own model:

| Agent | Role |
|---|---|
| `dev` | implements a ticket in a worktree, with TDD at the seams; also fixes bugs using the diagnosis method |
| `reviewer` | read-only: reviews tickets, re-assesses fixes and reviews the system on two axes |
| `qa` | verifies the system against the acceptance criteria, independent of whoever wrote the code |
| `security` | read-only: vulnerabilities in the diff, OWASP Top 10:2025 and the threat model |
| `ux-critic` | read-only: UX critique of the boards (Nielsen's heuristics, cognitive load, personas) before the layout gate |

### Project profiles

After the PRD, the team proposes a profile, and you confirm: **Light** (small project), **Standard** or **Full** (many screens, sensitive data, critical integrations). The profile reduces the amount of exploration, never the mandatory gates nor the requirement to prove things with real output.

### Supported UI bases

The design system is built **on the project's real base**, with no "neutral" version to port later. The architecture picks the base together with the stack:

| Base | Official tool used in the design system phase |
|---|---|
| shadcn/ui (React + Tailwind) | the `shadcn` skill ([docs](https://ui.shadcn.com/docs/skills)) |
| Material UI (React) | the `material-ui-*` skills from the `mui/material-ui` repository and `@mui/mcp` |
| Ant Design (React) | the `@ant-design/cli` CLI (`antd`) |
| Plain CSS (any stack) | none: the plugin's own path |

The visual direction produces a **`DESIGN.md`** ([open format](https://github.com/google-labs-code/design.md), version `alpha`) validated with `npx @google/design.md lint DESIGN.md`. It is the contract between the visual direction and any base.

## Customizing

Each skill is a folder in `skills/` with a `SKILL.md`. Each agent is a markdown file in `agents/`. Edit freely.

## Credits

The methods in this plugin lean on open-source projects that I recommend knowing:

- [mattpocock/skills](https://github.com/mattpocock/skills) (Matt Pocock, MIT)
- [obra/superpowers](https://github.com/obra/superpowers) (Jesse Vincent, MIT)
- [anthropics/skills](https://github.com/anthropics/skills), the `frontend-design` skill (Anthropic, Apache 2.0)
- [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (pbakaus, Apache 2.0)

The skills here are rewritten adaptations. The license notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

> **Note:** if you also have the plugins above installed, similar skills (interview, TDD, design) may trigger at the same time as the ones here. Prefer using only one set per project.

## License

MIT. See [LICENSE](LICENSE).
