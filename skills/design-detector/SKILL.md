---
name: design-detector
description: Internal team reference for running, with the stakeholder's permission, Impeccable's deterministic interface-quality detector (`impeccable detect`) over UI in code or over the snapshot of the boards, checking them against DESIGN.md. Covers permission, pinned version, diligence, commands, exit codes and how to read the result. Loaded by the layout and qa skills; it is not a phase.
user-invocable: false
---

# Design detector (optional, with permission)

`impeccable detect` is a third-party tool (Apache 2.0, npm package `impeccable`) that scans markup and styles and flags **62 rules** about "AI look" and interface quality (31 of each kind; 2 of them at *error* level), **with no language model and no API key**. It was tested in this plugin; the facts below come from that test, not from assumption.

## 1. Permission (once per project)

It is **third-party code run by `npx`**, with a native binary that cannot be reviewed by reading it. **Ask the stakeholder for permission**, saying: what it is; that it downloads packages from the npm registry (about 27 MB); and that it **only reads** the target's files. Without a "yes", **do not run it**. Record the answer in `docs/STATUS.md` (`subgate: detector, authorized (date)` or `declined`).

## 2. Diligence, with each new version

Before the first run and whenever the version changes:

1. **Pin the version:** `npm view impeccable version license` and **always use the explicit version** (`impeccable@<version>`). Version observed in the test: `4.12.1` (Apache 2.0).
2. **Without running anything**, check the package: `npm view impeccable@<version> scripts` (there must be no `preinstall`, `install` or `postinstall`) and, if you want, `npm pack` and read `cli/bin/cli.js`. In the test the main package had 7 files, no install script, and the entry script **refuses a binary whose SHA-256 does not match** the checksum file shipped in the package (fails closed); the platform binary comes from an optional package `@impeccable/cli-<system>-<architecture>`.
3. Tell the stakeholder that the binary is **static and stripped** (not reviewable by reading) and that the trust rests on the author, the checksums and the registry.
4. If the environment allows it (`unshare -rn`), **run without a network** on first use: the detector works offline once the package is on disk.

## 3. Commands

```
npx impeccable@<version> detect --json <target...>
```

- `<target>`: files or folders of markup (HTML, JSX, TSX, Vue, Svelte, the boards' `.dc.html`) or a **URL** of a running app. **Do not pass CSS-only files.** On the first run with `npx`, each version's help is the source of the flags: check with `npx impeccable@<version> detect --help`.
- Useful flags: `--list-rules` (catalog), `--scope type|layout`, `--viewport 390x844` (for a URL), `--changed` (only UI files changed in git), `--no-design-system` (ignores `DESIGN.md`), `--github` (GitHub Actions annotations) and `--sarif` (SARIF 2.1.0 log), the last two for CI.
- **Exit codes:** `0` no findings; `2` with findings; `1` a target could not be read.
- **Do not run** `npx impeccable install`, the `hooks`, `live` or `document` commands. The installer and `live` mode change files and settings, and `live` mode's "Apply" can trigger `codex` or `claude` with approvals turned off; `document` can rewrite `DESIGN.md`.

## 4. What it understands of our `DESIGN.md`

The detector **reads `DESIGN.md` in Google's format** (ours), **looking for it from the target, going up the folders**, and checks the screen against it: the rules `design-system-color`, `design-system-font`, `design-system-font-size` and `design-system-radius`. In the test, it flagged the color, font, radius and font size that were **outside** the system and **did not flag** what was inside. It is our "nothing outside the tokens" rule, verified deterministically; use it **instead of** writing a script that searches for `#rrggbb`. (The `DESIGN.md` that Impeccable itself generates follows the same format, so there is no format conflict; the only risk is it rewriting the file, which is why we do not run its commands that write.)

## 5. How to read the result

- The JSON output is a list of findings with `antipattern` (the rule id), `name`, `description`, `severity` (`error`, `warning` or `advisory`), `category` (`slop` or `quality`), `file`, `line` and a text with the measurement or snippet.
- **An empty result does not prove quality.** Report **what was scanned** (files, folders, URL). In the test, a sample with eight planted vices had only four classes detected in file mode (contrast, repeated font, nested cards and a skipped heading); a purple gradient, `transition: all`, `outline: none` and others got through. The detector **does not judge layout**.
- Contrast and legibility depend on the styles: if the warning says it **did not find a linked stylesheet**, the color and variable rules are **incomplete**. Run it over the project with the full structure (for example the repository root), never over a partial copy.
- For a rendered page (pixel contrast rules, small text), use the running app's **URL** (it uses the installed Chrome or Edge).
- **Separate the false positives**, with a justification. A rule silenced on purpose (for example, the brand font) uses the detector's own ignore mechanism, **with the reason recorded**.

## 6. Where it fits in the pipeline

- **Layout:** over the boards' snapshot (`docs/design/screens/`), as part of the structural verification. The test confirmed that it reads the `.dc.html` files and finds injected defects.
- **QA:** over the UI in code, before the report.
- **CI (if the stakeholder wants):** a PR that adds the step with the pinned version, under the usual confirmation.

## Attribution
A tool from pbakaus/impeccable (Apache 2.0), **triggered and not bundled**. See `THIRD_PARTY_NOTICES.md`.
