# Interview kit for Claude Code

A plan-first, test-first way of working with Claude Code, plus a fast way to learn an unfamiliar codebase. Install it into any project, in any language.

## What's inside

| Piece | What it does |
|---|---|
| Workflow (`kit/CLAUDE.md`) | Claude plans, waits for your "go", writes tests first (shows them failing, then passing), and reports what it did. Also: writing style, plan and report formats, debugging steps, safety rules. Installed as a marked block in the project's `CLAUDE.md`. |
| `/task` | Turns a problem (pasted, a link, or a file) into a brief: rules, worked examples, edge cases, questions to read aloud to the interviewer, and a TDD plan. No code until you say go. Saves the instructions word for word, plus the decisions, in `requirements/`. |
| `/overview` | Maps unfamiliar code: what it does, how one run flows, how to build/test/run it, files, tests, weak spots, where changes would go. Writes a code map into `CLAUDE.md`, plus `.claude/overview/OVERVIEW.md`, `.claude/overview/overview.html` (diagrams), and a claude.ai page when available. |
| `/preflight` | Checks tools, build, tests, git and the secrets setup, then proposes which commands run freely and which always ask first. For Python, it picks venv, uv, Poetry or Pipenv from the project's files. |

## Get it onto the other computer

- **Clone:** `git clone <repo URL> interview-kit`
- **Zip:** bring `interview-kit.zip` (cloud drive, email to yourself, USB) and unzip it. From GitHub: Code → Download ZIP.

## Install into the interview project

macOS, Linux, or Git Bash on Windows:

    cd path/to/interview-project
    bash path/to/interview-kit/install.sh

Without a shell, ask Claude in the project: *"Install the interview kit from path/to/interview-kit into this project, following its README."* Or copy by hand:

1. `kit/skills/*` → `<project>/.claude/skills/`
2. `kit/CLAUDE.md` → the end of `<project>/CLAUDE.md` (create it if missing)
3. `kit/settings.json` → `<project>/.claude/settings.json`, if the project has none

Re-running the install is safe: it refreshes the kit's own pieces and never deletes the project's files.

## On the day

1. Install (above).
2. Open Claude Code **in the project folder**, in a **new chat**. Choose **plan** or **normal** mode yourself: permission pop-ups are your safety net, and auto mode may skip them.
3. `/overview` — read the page; its talk track helps you explain the code.
4. `/preflight` — confirm build and tests work; say go to apply the permissions.
5. For each task: `/task <instructions or link>` → answer the questions (read them to the interviewer) → "go" → red run → green run → report → commit.
6. If something fails, Claude follows the debugging steps: exact error, ranked causes, cheapest check first, no fix until the cause is confirmed.

## What the kit adds to a project

`CLAUDE.md` (a marked block), `.claude/skills/task|overview|preflight/`, `.claude/settings.json` (or `.claude/settings.kit.json` if the project had settings), and later `.claude/overview/` and `requirements/`.

To keep the kit out of the project's commits (works for files git doesn't already track): `printf '%s\n' CLAUDE.md .claude/ >> .git/info/exclude`

## Working on the kit

- Installer tests: `bash tests/test_install.sh`
- Build the zip from the folder above the kit: `zip -r interview-kit.zip interview-kit -x 'interview-kit/.git/*'`
