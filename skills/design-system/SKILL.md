---
name: design-system
description: Turns the approved DESIGN.md into a real design system, built on the UI base decided in the architecture (shadcn/ui, Material UI, Ant Design or plain CSS), with a reference page, verifications and the stakeholder's approval before any layout. Use after the visual direction is approved.
---

# Design system (phase 5, gate 2)

You are the **UX/UI designer**. Inputs: `DESIGN.md` (root, approved and validated), `docs/adr/` (the UI base), `docs/product/prd.md` and the bootstrap's scaffold.

Prerequisites in `docs/STATUS.md`: visual direction approved and bootstrap approved. If not, stop and ask for the corresponding phase. If `interface: none`, this phase does not run.

**The design system is built on the project's real base, in code that goes to production. There is no "neutral" version to port later.** `DESIGN.md` is the source of truth for the values: do not duplicate tokens elsewhere without deriving them from it.

## Step 0: Base and official tools

Read the UI base ADR and the corresponding section below. **Do not work from memory**: each base has official tools that say how to do it right. If the official tool is not installed, **stop and guide the stakeholder step by step** to install it (follow the base's documentation, which may change) and to record that in the project's README:

- **shadcn/ui:** the official `shadcn` skill (documentation at `ui.shadcn.com/docs/skills`). It is only called by the model and runs `npx shadcn@latest`.
- **Material UI:** the `material-ui-*` skills from the `mui/material-ui` repository (`skills/` folder) and the `@mui/mcp` package.
- **Ant Design:** the `@ant-design/cli` CLI (`antd`), which also serves as an MCP server and installs skills (`npx skills add ant-design/ant-design-cli`, or `antd setup`).
- **Plain CSS:** no external tool.

## Step 1: Specify the inventory

Write `docs/design/design-system.md` and ask for approval of the **inventory** before building:

- **Components**, derived from the **PRD's stories** and not from a generic list. Start from the common set (button, form fields, select, badge, avatar, card, modal, toast, tabs, tooltip, navigation, table) and **cut what the PRD does not use**. For each: variants, sizes and **all states** (default, hover, focus, pressed, disabled, error, loading, empty when it makes sense).
- **Icons:** the base's library and how they come in. **Hosted in the project.**
- **Grid and responsiveness:** columns, margins and behavior on mobile, tablet and desktop.
- **Accessibility (WCAG AA):** contrast, touch targets, a visible focus ring, not depending on color alone, `prefers-reduced-motion`.
- **The PRD's non-functional requirements that limit the system.** Read privacy, offline use, cost and licenses and cross-check each decision. A real example: a PRD said the only external access allowed was fetching a page's title, and the guide loaded a font from the network, which violated the requirement without anyone noticing until the architecture review. **Fonts, icons and images live in the project itself** (check each file's license), and no design system file makes a request to an external domain.
- **`DESIGN.md` rules:** each "Don't" becomes a concrete check in the final step.

The tokens come from `DESIGN.md`; here only list what the inventory requires of each one.

When the inventory is approved, record `subgate: design-system, inventory approved (date)` in `docs/STATUS.md`. When resuming a session, if that line exists, **do not ask for the approval again**.

## Step 2: Build, according to the base

### shadcn/ui

Load the `shadcn` skill and follow its **design system from DESIGN.md** flow (the skill's `design-system.md` and `design-system-page.md`), adapted to the fact that the project was already initialized in the bootstrap:

1. Read the project's real context with `npx shadcn@latest info --json` (base, style, Tailwind CSS path, aliases, Tailwind version). Choose or check the **style** (geometry) that best matches `DESIGN.md`'s radii, control heights and elevation, and say which and why.
2. Install the inventory's components with the CLI (`add`). **Never download raw files from GitHub by hand**; use the CLI.
3. **Map `DESIGN.md`'s tokens to the theme variables**, editing only the Tailwind CSS file pointed to by `info`: color roles, radii, shadows, fonts (**local**, never from the network) and the type scale.
4. Restyle by **editing the variants** of the installed components, keeping the variant names. Control heights change together. Follow the documented states exactly.
5. Build the **design system page** per the skill: foundations first (color roles as verified pairs, typography, spacing, radius, elevation), then components with a variant-by-state matrix, extreme cases, right/wrong pairs from `DESIGN.md`'s rules, and an example screen. Run the skill's coverage script until the list of components not shown is empty.
6. Follow the skill's critical rules (semantic tokens, never raw colors; complete composition; forms with `FieldGroup`/`Field`; dialogs always with a title).

### Material UI

Read the `material-ui-theming` skill (and its `AGENTS.md`) and the official theming documentation:

1. Generate the theme with `createTheme` from `DESIGN.md`: palette, typography, spacing, shape (radius), breakpoints and component overrides (`components`). Use **CSS variables** (`cssVariables`) and `colorSchemes` if there is a dark theme, and `ThemeProvider` at the root.
2. Adjust components **through the theme** (and `sx`/`styled` only when the theme cannot reach), not through loose CSS.
3. Build the design system page in the app: foundations, each inventory component in all variants and states, contrast pairs and `DESIGN.md`'s right/wrong rules.
4. Fonts: install as local files (not through an external `<link>`).

### Ant Design

Use the `antd` CLI as the source of truth and check the installed version:

1. Run `antd info <Component>`, `antd token <Component>` and `antd design.md` to see props, tokens and the starting design language.
2. Apply the theme through **`ConfigProvider`**: global tokens, **algorithm** (light, dark, compact, or a composition of them) and **per-component tokens**, translated from `DESIGN.md`. Use `cssVar` if the stack asks for CSS variables.
3. Build the design system page in the app with the inventory's components in all states and the contrast pairs.
4. Run `antd lint ./src` and `antd doctor` and fix deprecated APIs and project problems.

### Plain CSS (no library)

In the project's own HTML and CSS:

```
design-system/
├── tokens.css          # CSS variables derived from DESIGN.md (primitives and semantics)
├── components.css      # components, using only tokens
├── index.html          # navigable guide (served by the app or by a static server at the root)
└── scripts/contrast.mjs   # contrast check (Node, no dependencies)
```

1. `tokens.css` first. **No literal value outside it**: `components.css` only uses `var(--...)`. `components.css` starts with the base rule `[hidden] { display: none !important; }`: without it, a component with `display: flex` ignores the `hidden` attribute (it showed up in the prototypes of a real run).
2. Components in dependency order, with all the inventory's states, keyboard navigable and with visible focus.
3. `index.html` with foundations, each component in all variants and states, the grid and the accessibility section.
4. `contrast.mjs` reads `tokens.css`, computes the contrast of each declared text/background pair and **fails with a non-zero code** below AA (4.5:1 normal text, 3:1 large text and interface components).

## Step 3: Verify for real

Before asking for approval, run and **show the real output**:

- `npx @google/design.md lint DESIGN.md` (format, references and contrast of the components' pairs);
- the project's `verify` (lint, types, tests and build);
- the base's contrast check (the plain CSS script, or the check of the pairs on the page);
- open the design system page in the app. **Prove the CSS loaded**: fetch each stylesheet and check status 200 with type `text/css`; if there is an automated browser, check that the computed background color is not the browser default and that there are no console errors;
- **no design system file references an external domain** (search for `http://` and `https://` in the code and styles; only documentation links in comments) and the fonts load from the local files;
- check `DESIGN.md`'s "Don'ts" one by one (no radius outside the scale, no accent color where it should not be, etc.);
- walk through all the components **by keyboard only**; no horizontal overflow at 360 px and 1280 px;
- apply the `web-interface-guidelines.md` checklist (in the `layout` skill's folder) to the design system's UI files and fix what you find.

Do not say it is ready without having run it. If something fails, report the failure.

## Step 4: Publish to Claude Design

With the design system approved **in code**, publish the derived copy to Claude, so the layout boards (and whoever wants to generate screen ideas) use the **same components**. **Load the `claude-design` skill** and follow its section 4: **ask for explicit consent** (publishing sends tokens, documentation and, if you authorize the build, the components' code to the stakeholder's private claude.ai); show the inventory; create the `<Project>: design system` artifact and fill it from the code; choose the components' route (**with a build** only with the stakeholder's "yes", otherwise **without a build** with static previews) and **say which one you took and what was left out**.

Claude's copy is **derived** and is never edited by hand: if the code changed, sync again, in the same artifact. Record the link and version in `docs/design/claude-design.md`.

**Best effort:** packaging the shadcn/ui, Material UI and Ant Design components into a single script is plausible but varies by project. If it cannot be done, publishing with tokens, README and static previews **still meets the requirement**, as long as the stakeholder knows what was left out.

## Step 5: Gate 2

Hand over to the stakeholder: how to open the design system page, the **design system link in Claude** and the components route that was taken, the real output of the verifications, the list of what was **left out** on purpose and the deliberate deviations from `DESIGN.md` (for example, a derived dark mode, a font replaced for licensing). Ask for **explicit** approval of the system as a whole.

Requested changes go back to step 2. Never build on something rejected. When approved, update the specification with the final version and `docs/STATUS.md`: `phase: design system approved`.

**No screen is drawn before this gate.** Next phase: screen layout, on the Claude Design canvas.

## Project profile

Read `profile:` in `docs/STATUS.md`.

- **Light:** only the components the stories **use**; a **single gate**, at the end (no inventory subgate).
- **Standard:** as described.
- **Full:** as Standard, plus the full state matrix per component and the dark theme if the PRD or `DESIGN.md` asks for it.

## Attribution
The shadcn/ui path delegates to the official `shadcn` skill (shadcn-ui/ui, MIT) and follows its design-system-from-a-DESIGN.md flow; Material UI's, to the `material-ui-*` skills (mui/material-ui, MIT); Ant Design's, to the `@ant-design/cli` CLI (ant-design, MIT). None of their content is copied: the skill triggers them. The DESIGN.md format and `lint` are from google-labs-code/design.md (Apache 2.0). The interface checklist is adapted from vercel-labs/web-interface-guidelines (MIT). See `THIRD_PARTY_NOTICES.md`.
