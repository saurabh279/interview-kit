---
name: task
description: Turn a new task or step (pasted text, a link, or a file) into a brief, edge cases, questions for the interviewer, and a TDD plan, with no code until the user approves. Use when the user types /task, or pastes or links instructions for a new task or numbered step (e.g. "Step 2: ..."). Do not use for general questions, follow-up questions about a task already planned, or bug reports.
argument-hint: <paste the instructions, a link, or a file path>
---

# /task — brief and plan for a new task

The user has given a new task:

$ARGUMENTS

If nothing was given above, ask the user to paste the instructions (or give a link or a file) and stop.

Follow the routine, writing style, testing rules, and plan format in `CLAUDE.md`. **Write no code and change no source files until the user approves the plan.**

## 1. Get and save the instructions

- **Link:** download the page read-only and keep only the instructions (drop menus and markup; keep examples and code blocks exactly). If the page needs a login you can't use, ask the user to paste the text.
- **File:** read it.
- **Name:** numbered instructions ("Step 2") go to `requirements/step2.md`; otherwise use a short name, e.g. `requirements/transfers.md`. If the name isn't clear, ask.
- Save the instructions **word for word** (no rewording, no summary) under a heading, with their source. For a link, leave out any secret in it, such as an auth code. This file and its `## Decisions` section are the only things you write before approval.
- If the file already exists, show what differs and ask before overwriting.

## 2. Gather context (read only)

- Read the earlier files in `requirements/` and the code that implements today's behavior (the code map in `CLAUDE.md` points to it; if there's no code map, suggest running `/overview` first).
- Note anything the instructions say about inputs, outputs, endpoints, file columns, formats, or where results go.
- **If the task comes with data** (files to download, endpoints to GET): download it read-only into a scratch folder — never submit anything — and look at it. Report facts with numbers: columns and how they changed, row counts by type, values outside the expected set, empty fields, duplicates, colliding IDs, number formats, line endings (CRLF, LF, mixed), and records the rules don't obviously cover. Data often contains planted edge cases (e.g. a $15,000 transfer from an account holding $412.01); each one becomes a question or a test. Try your scripts on a record with a known answer before trusting what they find.

## 3. Write the brief

Normal markdown, no code blocks, each section short.

**TASK BRIEF: \<name\>**

**Bottom line:** one or two sentences: what changes compared with today's behavior (or the previous step).

**What the data shows** (if there is data): a table of facts with numbers.

**Rules** — every rule that applies, including ones carried over unchanged:

| # | Rule (plain words) | vs. today | Source |
|---|---|---|---|
| R1 | … | same / NEW / CHANGED (was: …) / REMOVED | quote the few words it comes from |

Only list rules the instructions or existing code support. If a rule depends on your reading, it goes in Assumptions, not here.

**Worked examples:** one or two records traced through the rules with real numbers, like `acct 1001: $100 → withdraw $150 → −$50 → $25 fee → −$75`. Prefer records from the real data.

**Edge cases:**

| Case | What the rules say | Clear? |
|---|---|---|
| … | … | yes / ASK (→ Q#) / ASSUMED (→ A#) |

Always check: exact boundaries (equal, zero, empty, one, maximum), brand-new vs. existing records, records with no activity, negative or missing values, several events on one record, order of operations (file order; when fees or totals apply), unknown or differently spelled values (exact match? case?), duplicates and colliding IDs, rounding and precision (any percentage, division, or currency), dates and time zones, line endings and encodings, what happens on bad input (stop, skip, or report), re-runs, inputs that must not change, and whether earlier rules still hold.

## 4. Write the plan

Directly after the brief, write the plan in the `CLAUDE.md` plan format: Assumptions, Questions (numbered, each with your default), Not doing, **Tests first** (one test per rule and per edge case, with real inputs and expected values; include one test proving earlier behavior still works, and one proving inputs aren't changed when that applies), Changes with clickable `file:line` links, Risks, How we'll check it (red run, green run, and an independent check on real data), Decision.

- Compute every expected value with a tool, not in your head.
- Every Questions item matches an ASK row in the edge-case table. The interviewer answers the questions, so phrase each one so the user can read it aloud, with a concrete example from the data.

Then **stop** and wait for the user's answers and approval.

## 5. Record the decisions, then wait for go

- Update the tests table for any answer that differs from your default, and show only what changed.
- **Before writing any code**, append a `## Decisions` section to the task's file: each question with the interviewer's answer (or "default accepted: …"), plus the assumptions the user didn't correct. Do this even if the user just says "go", and say that you did it.
- Wait for "go", then follow the TDD rules in `CLAUDE.md`: tests, red run, code, green run, report. Before any real run with outside effects, do a dry run, show it, and ask.
