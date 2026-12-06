#!/usr/bin/env bash
# SessionStart hook for the barnraise plugin.
# Whatever is printed here enters the model's context (documented: SessionStart stdout).
# Keep the message short: it is paid for in every session.

cat <<'MSG'
[barnraise] Software development team plugin active.
If the user asks for a new tool, script, CLI, app, site, system or product to be built from scratch (**even a small one**; the process scales down with the project through its profiles), or asks to build something substantial, invoke the skill barnraise:squad BEFORE any other action. It runs the team (interview, PRD, architecture, bootstrap, design, layout, tasks, implementation, QA, security, delivery), with the user's approval at each step. Do not start building directly.
Do not use the team for fixes or changes to existing code, one-off tweaks or questions. If the user asks to skip the team, respect that.
Reply to the user in the language they write in.
MSG

STATUS="${CLAUDE_PROJECT_DIR:-.}/docs/STATUS.md"
if [ -f "$STATUS" ]; then
  printf '\nThis project already has docs/STATUS.md (project in progress). To resume, invoke barnraise:squad. Last lines:\n'
  tail -n 15 "$STATUS"
fi
