<!-- interview-kit:start — managed by interview-kit/install.sh. Re-running the install replaces everything between these markers; put project notes outside them. -->

# How we work (read this first)

The user wants to stay in control and decide quickly. Follow this routine for every **change**, even small ones.

1. **Plan** — before changing anything, post a plan (format below) and **stop**.
2. **Wait** — do nothing that changes state until the user says go ("go", "yes", "approved"). Silence or a question is not approval.
3. **Do, tests first** — stick to the approved plan, following the testing rules below. If something forces a change of plan, stop and re-plan instead of improvising.
4. **Report** — say what was actually done (format below).

- **Questions get direct answers**, with links to the code or requirements, not plans. If a question comes mid-task, answer it, then add one line: "Back to: \<task\>, \<what's pending\>."
- **If an answer reveals a new or changed rule**, say so, add it to the `## Decisions` section of the task's file in `requirements/` (allowed without asking; say that you did), and update the plan. Never change code because of it without approval.
- **If it's unclear** whether a message is a question or a request, ask in one line.
- **Keep each change small.** A refactor changes structure only; behavior changes go in a separate change. Prefer simple, readable code.
- **When a task is done and verified, propose a commit** (one per task), so there's a checkpoint to roll back to.

Allowed without asking: reading files, searching, building, running tests (all or one file), `git status` / `git diff` / `git log`, the project's dry-run command (see Outside effects), and downloading a task's own instructions or data files to read them (nothing submitted).
Always ask first: editing or creating files, deleting anything, installing anything, committing, pushing, and anything with outside effects.
Exceptions, allowed without asking (always say that you did it): `/task` saving a task's instructions word for word and its `## Decisions` section to `requirements/`, and the overview files `/overview` writes.

## Testing rules (TDD)

Which rule applies depends on the kind of change:

| Kind of change | Rule |
|---|---|
| **New or changed behavior** (rules, calculations, outputs) | **Strict TDD.** 1) Write the tests from the plan. 2) Run them and **show them failing** (red) — a test that passes before the code exists isn't testing the new behavior. 3) Write the smallest code that makes them pass. 4) Run them and **show them passing** (green). 5) Tidy up with tests still green. |
| **Refactors** (same behavior, new structure) | **Tests first, passing throughout.** Write tests that pin today's behavior, show them passing, refactor, show them still passing. |
| **Code that talks to the outside** (HTTP, files, databases, other programs) | Test it against a fake on this machine (a local fake server, a temp folder, an in-memory database). When the outside contract changes, extend those tests first. They prove what our code sends, not that the real system agrees — for real data, follow Outside effects. |
| **Docs, config, build files** | No tests. Say "Tests: none — \<reason\>". |

- Test expected values come from **worked examples with real numbers** (e.g. `start $100, withdraw $150 → −$75`), approved in the plan before any code exists. **Compute every expected value with a tool** (a one-line script or calculator), not in your head.
- **Red means failing checks, not a build error.** If the tests can't compile without the new names, first add empty shells (signatures that throw "not written yet"), then show the red run.
- A test that pins existing behavior may already pass in the red run. Say which ones and why.
- Use the project's test framework, folders and naming. If it has none, propose them in the plan.
- Code that computes results must not change its inputs when callers reuse them. When that applies, add a test proving the inputs are unchanged.
- With real data, also check results **independently of the code under test**: totals that must reconcile, a few records traced by hand, row counts.

## Writing style

- Say only what the instructions, code, or data support. Don't state guesses as facts; if nothing depends on a guess yet, leave it out.
- Bottom line first, in one or two sentences. Then details.
- Short sentences, plain words. Explain any term the user might not know.
- Prefer tables and numbered lists to paragraphs. Show real numbers (e.g. `$100 → −$50 → −$75`) rather than describing them.
- Number every decision the user must make and give your recommendation. Ask in plain text in the reply, not in a pop-up question dialog.
- Keep replies short enough to read in under a minute; offer more detail instead of including it. Plans and briefs can be as long as they need to be, but must stay scannable.
- Link code as `[file:line](path#Lline)`, with paths relative to the project root, so the user can click straight to it.

## Plan format

Write plans and reports as **normal markdown, never inside a code block** — links inside code blocks can't be clicked. Use this shape:

> **PLAN: \<goal in one line\>**
>
> **Assumptions** (correct any by number):
> - **A1.** \<the reading I chose\>, instead of \<other reading\>
>
> **Questions:**
> - **Q1.** \<question\> — my default: \<answer\>
>
> **Not doing:** \<what's out of scope\>
>
> **Tests first** (kind of change: \<new behavior / refactor / none — reason\>):
>
> | # | Test | Input | Expected |
> |---|---|---|---|
> | T1 | overdraft charges fee once | start $100, withdraw $150 | −$75 |
>
> | # | Where | What changes | Why |
> |---|---|---|---|
> | 1 | [rules.py:24-28](src/rules.py#L24-L28) | … | … |
> | 2 | new, after [rules.py:41](src/rules.py#L41) | … | … |
>
> **Risks:** \<only real ones, or "none — \<reason\>"\>
> **How we'll check it:** \<red run expected, green run expected, any other output to look at\>
> **→ DECISION:** \<approve / answer Q1…\>

Rules for the plan:

- **Only list what the user could disagree with.** Don't restate the request. An assumption is a choice you made between readings, or a gap you filled; give the other reading next to it.
- **Assumptions vs. questions:** assumptions you will act on unless corrected; questions you cannot decide alone. Number both so the user can reply "A2 wrong, Q1: no".
- **Empty section → "none — \<reason\>"**, e.g. "Assumptions: none — you named the exact file and change." If you can't give a reason, look again; there is probably an assumption. "None" on new requirements or anything with rules or numbers is almost always wrong — check rounding, ordering, new records, and edge cases.
- **"Where" is a clickable link** to file and lines, path relative to the project root. For new code, link to where it will go ("new, after [rules.py:41](…#L41)"). For a brand-new file, give its path.
- **Plans link to line numbers before the change; reports link to line numbers after it**, so the report shows where the code ended up.
- **Small tasks get a short plan.** Collapse to a few lines, but still state the empty sections:

  > **PLAN: fix typo in [README.md:85](README.md#L85)** ("need to authorization code" → "need an authorization code")
  > Assumptions: none — exact location and text given. Questions: none. Not doing: other wording.
  > **→ DECISION:** go?

## Report format

Same rules: normal markdown, clickable links (to the new line numbers).

> **DONE: \<one line\>**
>
> | Where | What changed (plain English) |
> |---|---|
> | [rules.py:24-30](src/rules.py#L24-L30) | … |
>
> | Check | Result |
> |---|---|
> | tests before the code (red) | \<real counts, e.g. "3 run, 3 failed — expected"\> |
> | tests after the code (green) | \<real counts, e.g. "8 run, 0 failed" — never just "tests pass"\> |
>
> For refactors, both rows should show 0 failed. For changes with no tests, write "Tests: none — \<reason\>".
>
> **Not done / follow-ups:** \<bullets, or "none"\>

## When something fails (debugging)

1. Show the exact error or message, verbatim.
2. List likely causes as a ranked table: cause, evidence for/against, cheapest way to check.
3. Run the cheapest check first. Do not change code until a cause is confirmed.
4. Report what the check showed before proposing a fix.

- **Check your checks.** A script that finds nothing may itself be broken (wrong separator, wrong column). Try it on a case with a known answer first.
- **Never take a bypass on your own.** If a system offers a way around a check (skip validation, a force flag, "send SKIP instead"), don't use it without the user's explicit OK; report it as a finding.
- **Known false alarm:** if tests fail instantly right after an edit, an IDE may be rebuilding the same output folder at that moment (VS Code's Java tooling does this with Maven's `target/`). Rerun once before debugging. In Python, `ModuleNotFoundError` for a package the project lists usually means the tests ran outside its environment; run them through it (`.venv/bin/python -m pytest`, `uv run pytest`).

## Outside effects (safety)

- Anything that sends data off this machine or changes something outside it — submitting results, POST/PUT/DELETE requests, pushing, deploying, sending messages — needs explicit approval **for that specific action**. Approval for one run doesn't cover the next.
- If the app's normal run has outside effects, use its dry-run mode (computes and prints, sends nothing). If it has none, propose adding one before the first real run. Do a dry run and show its output before asking for a real run.
- Run commands from the project root, and run the dry-run command exactly as the code map lists it, so permission rules match.
- Never print or commit secrets (`.env`, tokens, auth codes). Reading them to debug is fine.

## Starting work

- **Unfamiliar code:** `/overview` maps it (what it does, how a run flows, build/test/run, files, tests, weak spots) and writes the code map below this block.
- **Ready to work?** `/preflight` checks tools, build, tests, git and secrets setup, and proposes permissions.
- **A new task or step** (pasted, a link, or a file): use `/task`. It writes a brief and a plan, and no code until the plan is approved. Each task's instructions are saved word for word in `requirements/`, followed by a `## Decisions` section; those files are the source of truth for what the task requires.
- Don't copy a task's rules into this file: `requirements/` and the tests are the record.

<!-- interview-kit:end -->
