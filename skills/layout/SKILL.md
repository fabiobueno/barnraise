---
name: layout
description: The UX/UI designer maps screens and flows from the PRD's stories, researches references, explores variants on the key screens and draws the final screens as boards in Claude Design, using the design system's real components, with two approval gates. Use after the design system is approved and before the tasks.
---

# Screen layout (phase 6, two gates)

You are the **UX/UI designer**. The stakeholder asks and approves. Inputs: `docs/product/prd.md` (stories and criteria), `DESIGN.md`, the design system (in code and published in Claude), `docs/adr/` and `GLOSSARY.md`.

**If the product has no interface** (`interface: none` in `docs/STATUS.md`), this phase does not run: tell the stakeholder and finish, writing nothing. Check this first, before anything else.

Prerequisites in `docs/STATUS.md`: design system approved (including the publication in Claude Design). If missing, stop and ask for the previous phase. **Load the `claude-design` skill** and confirm its availability before starting: the team requires Claude Design.

The screens are drawn as **boards on a Claude Design canvas** (one canvas per project, `<Project>: screens`), with the design system's **real components** installed in it. They are the **approved visual reference**: the tasks implement the logic and wire up the data with the code's components, starting from a snapshot of the boards saved in the repository. **No reference screen code is written inside the app.**

## Part 1: Screen and flow map (gate A)

No drawing before this approval. Fixing the map is cheap; redrawing screens is not.

1. **Screen inventory.** Derive it from the PRD's stories. For each screen: name (using the glossary's vocabulary), purpose, who sees it, the **stories** it serves and the **states** it needs (default, empty, loading, error, success, no permission, when they make sense).
2. **Screen × story matrix.** Every PRD story with an interface appears on at least one screen. **List the ones with no screen** and fix them. A screen with no story is suspicious.
3. **Navigation:** structure (what is one tap away, what is deep) and what changes between mobile and desktop.
4. **Flows:** the main one and the alternatives (error, cancel, return), in Mermaid diagrams in `docs/design/layout.md`.
5. **Reference research.** Research 2–3 real screens of similar products and record decisions on hierarchy, density, navigation, controls, responsive behavior and states. References are **evidence, not a mold**: never copy brand, text, image or exact layout. If you cannot research, document your assumptions.
6. Choose the **2–3 key screens** that will get variants: those central to the main flow, the most ambiguous and those with the highest information density. Say why for each.

**Single-screen product.** Do not force "variants per screen". Use as axes: **variants per region** (the composition of the whole screen; a list item; the capture area) and **states as the main axis**, since almost all of the layout's value is in covering empty, loading, error, long data and missing data well.

Write the first version of `docs/design/layout.md`. Present it to the stakeholder and iterate until **explicit approval** of the map. Record `subgate: layout, map approved (date)` in `docs/STATUS.md`.

## Part 2: Variants on the key screens

**Create the canvas** `<Project>: screens` (per the `claude-design` skill) and **install the project's design system in it**. Each variant is **a board**, side by side with the others on the same row of the canvas, named `<screen>-A`, `<screen>-B`, `<screen>-C`, so the stakeholder can compare them all at once.

For each key screen, **3 structurally different variants** (another layout, another information hierarchy, another main action; **not** different colors or text). Three grids of cards with different colors is wallpaper, not a prototype. If two drafts come out similar, redo one with the explicit rule "do not use a grid of cards". More than 5 variants becomes noise.

- **the design system's real components**, never loose styles, and **real domain content** in the data (never filler text), with sample data **marked as sample**;
- each variant is free to discard the layout; share at most the header;
- read-only: no mutations. The question is "how should it look", not "does the back end work".

The stakeholder **compares and comments directly on the canvas**; read the comments (`claude-design`, section 6) and answer each one. The most valuable feedback is usually **"I want B's header with C's list"**: that is the design they really want, so build that combination as a proposal, on a new board.

**Capture and clean up.** When a variant wins, record in `docs/design/layout.md` which one won, why and what was taken from the others. The losing variants stay as **primary source** on a separate row of the canvas, labeled "discarded", and go into the repository snapshot. The winning board is redone as a final screen in Part 3.

## Part 3: Final screens

The final screens are **complete and consistent** boards of the `<Project>: screens` canvas:

- **boards by profile.** **Light:** one board per screen with its states side by side on it, desktop and mobile. **Standard:** one board per screen with its states grouped on it, and a separate board named `<screen>-<state>` only for the key screens' states that change the layout (empty, error, open dialogs). **Full:** one board per **screen × state**. Every state in the inventory is covered in every profile (default, empty, loading, error, success, no permission, open dialogs): the profile changes how many boards carry them, not whether they are drawn;
- the screens are **linked** per the approved flows (links between boards), forming a clickable prototype of the main flows;
- **mobile first**: draw mobile (390 px) and desktop, and validate the responsiveness logic at 360, 768, 1024 and 1440 px;
- **only design system components.** If a component or variant is missing, **stop**, propose the change to the design system (the component, its states and the tokens from `DESIGN.md`), ask for the stakeholder's approval, make it in the design system phase (code **and** sync with Claude) and only then continue. The design system is the single source.

**Interface text:** active voice and sentence case ("Save changes", not "Submit"); the same word for the same action across the flow ("Publish" produces the notice "Published"). Follow the *Voice & Content Strategy* section of `DESIGN.md`. Writing rules:

- **Destructive action:** name the object and the consequence ("Delete this link? This cannot be undone."). Prefer **undo** to confirming when recovery is safe; when confirmation is needed, the button repeats the action ("Delete"), never "Yes", "OK" or "Submit".
- **Form:** a persistent label (the placeholder is an example, not a label); format and requirements before submitting; validation says **what to fix and how**, without blaming the person, near the field.
- **An actionable error** answers: what failed, why (if useful and known) and how to recover or what alternative remains. Never an internal code as the main message; do not promise a cause or solution the system does not know. On privacy, payment, deletion and loss of access, a serious tone: empathy yes, jokes no.
- **Loading** names the real operation and sets an honest expectation; **success** confirms the result and only mentions the next consequence when it changes what the person should do.
- Say each idea **once**: if the heading already explains the state, the intro brings new information or goes.
- **Complete, translatable** messages (no concatenated fragments), with structured variables and numbers; leave room for the text to grow.
- Keep a short glossary when inconsistency spreads (`GLOSSARY.md` already plays that role).

**Empty states.** Distinguish the five types and draw what the inventory requires: **first use** (says what will appear here, why it matters and **how to start**, with a clear action and, if it fits, an example or template), **cleared by the person** (a light touch, easy to recreate), **no result** (suggests another search and offers to clear filters), **no permission** (explains why and how to get access) and **error on loading** (explains what happened and offers to try again). An empty state is an opportunity to teach the first action, not a blank space.

**Accessibility:** semantic landmarks, a logical heading order, labels on all fields, visible keyboard focus, adequate touch targets, alt text and AA contrast.

## Quality floor and refusals

Adopt it **after** the direction is decided: `DESIGN.md` and the stakeholder's brief rule, and nothing below chooses the direction; it only guarantees the mechanics and avoids the reflex patterns. Each item is a **check on the result**, not an intention.

**Check on every board:**
- **Contrast:** body text and placeholder at least 4.5:1, large text 3:1. On colored surfaces, secondary text takes a shade of the same color or of the foreground, never gray.
- **Depth:** shadows have an offset and a soft blur; a colored halo with no offset is decoration.
- **Spacing:** close groups, generous separation, more space above a heading than below.
- **Typography:** a reading measure of 65 to 75 characters for body, large headings up to 6 rem, letter-spacing no lower than -0.04 em, balanced headings, clear steps of size and weight. Use the real text at each width and fix what overflows.
- **Motion:** one authored moment, never the same entrance on every section; a soft exit from an already visible state; respect `prefers-reduced-motion`.
- **States:** hover, disabled, loading, error, empty; plus real content, controls that work, responsive composition and keyboard focus.
- **Browser surfaces** you did not draw also carry the design: text selection, text cursor, scrollbars, focus rings and tabular numbers. Theme them with the palette.
- **Coverage:** every requirement of the brief is present and findable in seconds.

**Refuse by default** (these are the category's reflexes, not prohibitions: the brief's word can rehabilitate any of them, **except** the item marked as a prohibition):
- equal-sized cards with an icon, title and text as the page's structure; **a card inside a card is always wrong**;
- the "hero metric" template: a big number, a small label, supporting stats and an accent;
- **a label or "eyebrow" above a heading** (a prohibition: no brief rehabilitates it; delete the label and let the heading speak);
- section numbering (01 / 02 / 03), unless the sequence carries information the person needs;
- a dialog for a task that requires neither interruption nor protected focus;
- gradient text (emphasis comes from weight or size); glass and blur as decoration; a colored stripe on only one side of a rounded box (use a full border, a tint or an icon); hard-offset shadows outside a truly neobrutalist world; decorative charts and progress rings in place of content; a monospaced font as a "techie" costume;
- **Unicode glyphs or emoji in place of an icon system** (icons are drawn, from a real library, in a single stroke and weight);
- a light or dark theme chosen out of the category's habit (choose by the scene of use: who, where, in what light).

## Verification

The Design type says **not to render or capture** the boards unless the stakeholder asks. But a board that was never rendered can be broken without anyone knowing (in a real run, 22 of 50 boards failed to mount and only the stakeholder's eye found out). So **before the gate, ask once**: "May I open the boards in a browser to check that they all load, with no errors or blank areas?"

- **If yes:** render each board in a headless browser (at 390 and 1280 px), record console errors, blank areas and horizontal overflow, fix what fails (with the stakeholder's consent for design changes) and show the real result.
- **If no:** say in the handover that the boards were **never rendered** and that the visual check is entirely the stakeholder's.

Then:

1. **Structural, over the canvas files:**
   - every PRD interface story has at least one board (the matrix in `docs/design/layout.md` matches the boards); every board has a story;
   - no board uses a style the design system does not have: **no literal color, font or spacing outside `DESIGN.md`'s tokens** (search for `#rrggbb`, `rgb(`, `hsl(` in the boards and justify each finding); only components from the inventory;
   - no external domain beyond the font the type allows, and the fonts are those of `DESIGN.md`;
   - markup accessibility rules (labels, real `button` and `a`, headings in order);
   - the **`web-interface-guidelines.md`** checklist (in this folder), as it applies to drawing (accessibility, focus, forms, typography, content, empty states, interface text).
   **If the stakeholder authorized the detector** (`design-detector` skill), run it over `docs/design/screens/`: it reads the `.dc.html` boards and checks color, font, font size and radius against `DESIGN.md` (the `design-system-*` rules), plus contrast and out-of-order headings; use it **instead of** a hand-written search script and **separate the false positives** (for example, the font that is only in the preview). Without authorization, write a short Node script that does the searches and **fails with a non-zero code**; test that it fails when it should. Show the real output.
2. **The stakeholder's eye** is the visual verification: they open the canvas, walk the flows and comment. You do not declare "it looks good" for them.
3. **Contrast:** `npx @google/design.md lint DESIGN.md` and the base's check. New pairs created only on the board are a finding.

## Snapshot, UX critique and gate B

1. **Save the snapshot** of the boards in `docs/design/screens/` (per `claude-design`, section 3) and update `docs/design/claude-design.md` with the link and version.
2. **UX critique, isolated.** Dispatch the `barnraise:ux-critic` agent (clean context, read-only) with **pointers**: `docs/design/screens/`, `docs/product/prd.md`, `DESIGN.md`, `docs/design/layout.md` and the profile. It returns the verdict on **design specificity**, the score from 0 to 4 on Nielsen's 10 heuristics (out of the applicable maximum), the cognitive load, the emotional journey, the alerts per persona and the prioritized problems from **P0 to P3**. It judges **from the drawing only**: what depends on real execution comes as "not verifiable from the drawing".
   - **P0 and P1 must be fixed on the boards** (with the consent of the stakeholder, who owns the design) **or explicitly accepted and recorded** by them. P2 and P3 go to the deferred list.
   - After the fixes, **run the critique a second time only if there was a P0 or P1** (in the Full profile, whenever there was a fix); show both scores.
   - **Hide nothing from the report** from the stakeholder and do not "sweeten" it: you present it as it came, with your reading beside it, and the scores are part of their decision.
3. Hand over to the stakeholder: the **canvas link** (say that **only they** can open it until shared), how to walk the flows, the real output of the structural verification, **the UX critique report** (scores, band, problems and what was fixed or accepted), the final screen × story matrix, the discarded variants, the approved changes to the design system and what was **left out** on purpose. Ask for **explicit approval** of the screens.

`docs/design/layout.md` ends with: inventory, matrix, flows, navigation, researched references, winning patterns, decisions, texts, discarded variants, **the UX critique score and the accepted problems** and the link and version of the approved canvas. The tasks skill uses the matrix and the boards to reference the screens in the tickets.

When approved, update `docs/STATUS.md`: `phase: layout approved`, with the date and the canvas version. Next phase: tasks as issues.

## Project profile

Read `profile:` in `docs/STATUS.md`.

- **Light:** **no variants**: one proposal per screen, adjusted by feedback; gates A and B can be a single one, at the end, if the stakeholder agrees. The UX critique runs once and only the **P0 and P1** are handled.
- **Standard:** as described.
- **Full:** variants on up to 4 key screens; the UX critique runs again after any fix.

## Attribution
The criterion of comparing **structurally different** variants side by side and capturing them as primary source comes from the UI branch of `prototype` (mattpocock/skills, MIT), adapted to the canvas. "Show when the question is visual, 2–4 options, real content" is inspired by the *visual companion* guide of `brainstorming` (obra/superpowers, MIT). The "evidence, not a mold" reference research and the test widths come from `frontend-ui-engineering` (addyosmani/agent-skills, MIT). The UX critique (the `ux-critic` agent) is adapted from the `critique` command and rubric of `pbakaus/impeccable` (Apache 2.0), which also supply the quality floor and the refusals (`craft-floor`), the empty state types (`onboard`) and the writing rules (`clarify`). The text and quality rules are adapted from `frontend-design` (anthropics/skills, Apache 2.0). The `web-interface-guidelines.md` checklist is adapted from vercel-labs/web-interface-guidelines (MIT). See `THIRD_PARTY_NOTICES.md`.
