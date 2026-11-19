---
name: overview
description: Map an unfamiliar codebase fast - what it does, how one run flows, how to build, test and run it, which files and tests matter, weak spots, and where changes would go. Writes a code map into CLAUDE.md, a markdown overview, a local HTML page with diagrams, and a claude.ai page when available. Use when the user types /overview or asks to understand, map, or ramp up on the code.
argument-hint: "[optional: a folder or area to focus on]"
---

# /overview — learn this codebase fast

Goal: in a few minutes, the user can explain the code out loud: what it does, how one run flows, where things live, how it's tested, what's fragile, and where a change would go.

Focus (optional): $ARGUMENTS

**What this skill writes.** Running `/overview` is the user's approval for these, and nothing else:

1. A code map in `CLAUDE.md`, between `<!-- overview:start -->` and `<!-- overview:end -->`. Replace that block if it's already there; create `CLAUDE.md` if it's missing; never edit inside the `interview-kit` block.
2. `.claude/overview/OVERVIEW.md`
3. `.claude/overview/overview.html`
4. A claude.ai page made from the HTML, if an Artifact tool is available.

Don't change any other file. Don't run the app for real (see Outside effects in `CLAUDE.md`); a dry-run mode is fine.

## 1. Survey (read only)

- List the tree, skipping build output and dependencies (`.git`, `node_modules`, `target`, `build`, `dist`, `out`, `.venv`, `venv`, `vendor`, `__pycache__`). If there are more than about 200 source files, map the top level first, then ask which area to go deeper on (or use the focus above).
- Read the README and anything that says how to build and run: `pom.xml`, `build.gradle*`, `package.json` (scripts), `pyproject.toml`, `requirements*.txt`, `setup.py`, `go.mod`, `Cargo.toml`, `*.csproj` / `*.sln`, `Gemfile`, `Makefile`, `Dockerfile`, `docker-compose*`, CI files (`.github/workflows/*`). For env samples (`.env.sample`, `.env.example`), note variable names only; never print values from a real `.env`.
- Find the entry points (main functions, CLI scripts, server start, package scripts) and **follow one run from start to end**: where input comes from, what processes it, where output goes. Note every place the code touches the outside: network calls, files, databases, environment variables, the clock, randomness.
- Find the tests: framework, folders, number of test files and tests, and what each covers. Note important code with no tests.
- Look for: how money or precise numbers are stored (float vs. decimal), dates and time zones, error handling (throw, log, ignore), global state, TODO/FIXME comments, duplicated logic, anything surprising.
- If it's a git repo: `git log --oneline -15` shows what changed recently.

## 2. Verify

- Build and run the tests (allowed without asking). Record the exact commands and the real counts ("23 run, 0 failed"). If the build or tests fail, show the error verbatim and say so in the overview; don't fix anything.
- Don't run the app for real. If it has a dry-run mode, run that and note what it prints.

## 3. Write the outputs

Every claim points to evidence: a `file:line` link, a command and its output, or a quote from the README. Mark anything inferred "(inferred)", or leave it out if nothing depends on it.

**Sections** (the same in OVERVIEW.md and the HTML page):

1. **30-second version** — what it does, in 2–3 plain sentences; language, framework, main libraries.
2. **Build, test, run** — table: task | exact command | outside effects? | result now (real counts). For Python, name the environment tool (venv, uv, Poetry, Pipenv) and write commands through it (e.g. `uv run pytest`).
3. **How one run flows** — a diagram, then 3–6 numbered steps with `file:line` links. Mark clearly where the code crosses to the outside (network, files, database).
4. **Files** — table: file | role, in one line. Important files only; group the rest ("12 model classes in `src/models/`").
5. **Tests** — table: test file | what it covers | number of tests. Then the gaps: important code with no tests.
6. **Data and interfaces** — inputs and outputs: file formats and columns, endpoints and payloads, database tables, environment variables (names only).
7. **Conventions** — patterns to follow when changing code (e.g. money as `BigDecimal` in Java or `Decimal` in Python, errors as exceptions, where config lives, naming).
8. **Weak spots** — fragile or surprising code, each with a link and one line on why (e.g. "a duplicate account silently overwrites the first: [Rules.java:15](src/Rules.java#L15)").
9. **Where changes will likely land** — for a new rule, endpoint, or field: which files to touch, and in what order (tests first).
10. **Questions for the interviewer** — what the code can't answer, phrased so the user can read them aloud.

**Each output:**

- **CLAUDE.md code map** (for Claude; keep it short): build/test/run table with exact commands, files table, conventions, weak spots, and a link to `.claude/overview/OVERVIEW.md`. Put it after the `interview-kit` block, between the overview markers.
- **OVERVIEW.md** (for the user, in the editor): all sections. Draw diagrams as text inside a code block, so they render everywhere, with labeled arrows, e.g.

      input.csv ──read──▶ Parser ──rows──▶ Rules ──balances──▶ Client ──POST──▶ server
                                                                    └─ outside ─┘

- **overview.html** (for the user, in a browser): one self-contained file — inline CSS and inline SVG, no scripts, no external files or fonts — readable in light and dark mode (`prefers-color-scheme`) on a laptop screen. Same sections, plus at least one SVG diagram: the run flow, with labeled arrows and the outside boundary highlighted. Add a second diagram only if it shows something the first can't (e.g. how stages chain).
- **claude.ai page:** if an Artifact tool is available, publish the same page with it (follow that tool's own instructions; the page is private to the user's account) and give the link. If not, say so and point to the local file.

## 4. Report

- Bottom line in 1–2 sentences.
- **Talk track:** five lines the user can say out loud — what it does, how one run flows, how it's tested, what's fragile, where we'd change it.
- Links to the outputs (and the page, if published).
- Build and test results with real counts.
- Numbered questions for the interviewer, with your recommendation where you have one.
