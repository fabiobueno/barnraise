# Web interface checklist

A UI review list. Used by the **layout** and **design system** phases, and afterwards by code review.

> Adapted from *Web Interface Guidelines* (vercel-labs/web-interface-guidelines, `command.md`, MIT, Copyright (c) 2025 Vercel Labs). **Changes:** the Title Case rule was removed (our interface text uses sentence case); the hydration-safety section was removed (specific to SSR with React); JSX and Tailwind examples were generalized. The rules are guidelines to check, not laws: if a rule does not apply to the project, say so instead of forcing it. See `THIRD_PARTY_NOTICES.md`.

## How to apply

1. Read the UI files in scope (screens, components, styles).
2. Check each applicable rule.
3. Report **only the problems**, grouped by file, in the format `file:line - problem`, kept short. A file with no problems: `✓ ok`. No preamble; explain only when the fix is not obvious.

## Accessibility

- An icon-only button has an `aria-label`.
- A form control has a `<label>` or `aria-label`.
- An interactive element works by keyboard.
- `<button>` for actions, `<a>` for navigation (never `<div onClick>`).
- An image has `alt` (or `alt=""` if decorative); a decorative icon has `aria-hidden="true"`.
- An asynchronous update (notice, validation) uses `aria-live="polite"`.
- Semantic HTML before ARIA. Headings in order (`h1` to `h6`); a "skip to content" link.
- Meaningful media has captions, a transcript or a description; media controls work by keyboard.

## Focus

- An interactive element has a visible focus.
- Never `outline: none` without a focus replacement.
- Prefer `:focus-visible` to `:focus`; `:focus-within` for composite controls.
- Headers, footers and fixed layers do not cover the focused element.

## Forms

- Fields have `autocomplete` and a meaningful `name`; correct `type` and `inputmode`.
- Never block pasting (`paste` with `preventDefault`).
- Clickable labels; checkbox and radio with the label and control as a single click target.
- No spellcheck on e-mail, code and username.
- The submit button stays enabled until the request starts; show progress during it.
- Errors beside the field; focus on the first error on submit.
- A placeholder ends with `…` and shows an example.
- Warn before leaving the page with unsaved changes.

## Animation

- Respect `prefers-reduced-motion`.
- Animate only `transform` and `opacity`. Never `transition: all`: list the properties.
- Correct `transform-origin`; animations interruptible by user action.
- Automatic motion longer than 5 seconds, next to other content, has a pause. Decorative loops stop under `prefers-reduced-motion`.

## Typography

- `…` and not `...`; curly quotes “ ”.
- A non-breaking space between a number and its unit (`10 MB`) and in brand names.
- Loading states end with `…` (`Saving…`).
- `font-variant-numeric: tabular-nums` on columns of numbers.
- `text-wrap: balance` or `pretty` on headings.

## Content

- Text containers handle long content (`truncate`, `line-clamp`, `break-words`); flex children need `min-width: 0` to truncate.
- Handle empty states; never render a broken UI with an empty list or text.
- User content: think short, medium and very long.

## Images

- `<img>` with explicit `width` and `height` (avoids layout shift).
- Below the fold, `loading="lazy"`; a critical image above the fold with `fetchpriority="high"`.

## Performance

- Lists with more than 50 items: virtualize or use `content-visibility: auto`.
- No layout reads in render (`getBoundingClientRect`, `offsetHeight`); batch DOM reads and writes.
- Prefer uncontrolled fields; controlled ones must be cheap per keystroke.
- `preconnect` for CDN domains; critical fonts with `preload` and `font-display: swap`. **If the project forbids external access, none of this applies: host locally.**
- Prefer `<video autoplay muted loop playsinline>` to an animated GIF.

## Navigation and state

- The URL reflects the state (filters, tabs, pagination, open panels in parameters).
- Links are `<a>` (Cmd/Ctrl+click and middle click work).
- Destructive actions ask for confirmation or offer undo; they are never immediate.

## Touch and interaction

- `touch-action: manipulation`; `-webkit-tap-highlight-color` set on purpose.
- `overscroll-behavior: contain` on modals, drawers and panels.
- While dragging: no text selection, `inert` on the dragged element.
- Gestures (drag, swipe, pinch) have a touch/click and keyboard alternative, unless essential.
- `autofocus` sparingly, only on the main field and on desktop.

## Safe area and layout

- Edge-to-edge layouts use `env(safe-area-inset-*)`.
- Avoid unwanted scrollbars; fix overflowing content.
- Prefer flex and grid to JavaScript measurement.

## Dark theme

- `color-scheme: dark` on `<html>` in dark themes; `<meta name="theme-color">` equal to the background.
- A native `<select>` with explicit `background-color` and `color`.

## Language and formats

- Dates, times, numbers and currencies with `Intl.*`, never fixed formats.
- Detect the language through `Accept-Language` or `navigator.languages`, not by IP.
- Brand names, code tokens and identifiers with `translate="no"`.

## Hover states

- Buttons and links have `hover`. Hover, active and focus increase contrast relative to rest.

## Interface text

- Active voice ("Install the CLI", not "The CLI will be installed").
- Specific labels ("Save API key", not "Continue").
- Numbers as numerals ("8 deployments").
- Error messages give the fix or the next step, not just the problem.
- Sentence case in headings and buttons; second person, no first person.

## Patterns to always flag

- `user-scalable=no` or `maximum-scale=1` (blocks zoom).
- `paste` with `preventDefault`.
- `transition: all`.
- `outline: none` without a focus replacement.
- Navigation through `onClick` with no `<a>`; a `<div>` or `<span>` with a click.
- An image without dimensions; a large list without virtualization.
- A field without a label; an icon button without an `aria-label`.
- A date or number format fixed in code.
- `autofocus` without justification; an animated GIF where a video fits.
- An action only by gesture, with no touch and keyboard alternative.
