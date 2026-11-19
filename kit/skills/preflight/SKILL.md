---
name: preflight
description: Check that this project is ready to work in - tools installed, build and tests passing, git set up, secrets file in place, outside effects understood - and propose safe-vs-ask permission rules for it. Use when the user types /preflight, asks whether they're ready to start, or asks to set up permissions for this project.
---

# /preflight — are we ready?

Read-only checks first, then a plan for any setup changes, then **stop** for go. Never print secret values.

## 1. Checks (allowed without asking)

| Check | How |
|---|---|
| Tools | The runtime and build tool this project uses, with versions (e.g. `java -version` and `mvn -v`, `node -v` and `npm -v`, `python3 --version` and `pytest --version`, `go version`, `cargo --version`, `dotnet --version`). If one is missing, say exactly what and how to install it (installing needs approval). |
| Build | The project's build command; did it succeed? |
| Tests | The project's test command; real counts ("23 run, 0 failed"). |
| Git | Is it a repo? Which branch; is the tree clean? If it isn't a repo, recommend `git init` and a first commit as a rollback point (needs approval). |
| Secrets setup | Does the app need `.env` or similar? Compare variable **names** in `.env.sample` / `.env.example` with `.env`. Is `.env` git-ignored? |
| Outside effects | Does a normal run contact a server, database, or other system? Is there a dry-run mode? If not, the plan for the first real run should add one. |
| Claude mode | Remind the user: permission pop-ups are the safety net; plan or normal mode keeps them, auto mode may not. |

If `CLAUDE.md` has no code map, suggest running `/overview` first (it finds the commands).

## 2. Permissions plan

Propose rules for `.claude/settings.json`. If `.claude/settings.kit.json` exists (the install leaves it when the project already had settings), merge its rules in and remove it.

- **allow:** the exact build and test commands (including the one-test form, e.g. `Bash(mvn test -Dtest=*Test)`), the exact dry-run command, and `git status` / `git diff` / `git log`.
- **ask:** the real run command(s) and anything else with outside effects, `git push`, and shell wrappers (`bash -c`, `sh -c`, `zsh -c`, `zsh -ic`) so commands can't slip past the ask rules inside a wrapper.

How the rules behave (mention only what's relevant): deny beats ask beats allow, however specific the rule; `*` matches anything and can go anywhere; `:*` at the end matches the command followed by anything; in `a && b` each part must be allowed on its own; a command with anything added (e.g. `| head`, `2>&1`) no longer matches an exact rule.

Show the exact JSON change as the plan and stop for go. After writing it, ask the user to check that one allowed command runs without a pop-up and one ask command shows one. If a rule doesn't take effect, start a new chat.

## 3. Report

A readiness table (check | result, with real output), anything blocking, and numbered decisions with your recommendation.
