---
name: dooku-review
description: Optional review of the current branch. Runs the doc check that the server runs on a pull request, audits which docs own which files, compares the docs with the code change, and reports code the task works without. Run it only when the user asks for it.
disable-model-invocation: true
---

Review the changes on the current branch and report what you find to the user. This skill is optional and runs only when the user asks for it. Change no files, unless the user then asks for a fix.

The base branch is the branch this one will be merged into. Use `origin/main` unless the user names another. Replace `<base>` in the commands below with it.

## 1. Doc check

1. Run `git fetch origin`.
2. Run `bash .githooks/check-docs.sh base <base>`. This is the command the server runs on a pull request. It checks committed changes only.
3. If `git status --porcelain` prints anything, also run `bash .githooks/check-docs.sh tree`, which checks the uncommitted changes.
4. Report each command's output exactly. A command that prints nothing and exits 0 passed.

## 2. Ownership audit

1. Run `bash .githooks/check-docs.sh audit`. It checks every file in the working tree, including files this branch does not change. Its findings are advisory: it prints them and exits 0. Exit 1 means that it could not run.
2. Report the output. If it has more than 30 lines, give the number of files per folder for each kind of finding instead.

## 3. Doc comparison

1. Read `.github/instructions/doc-review.instructions.md`. Apply its checks to the change, and report each finding to the user instead of as a pull request comment.
2. Read the change, including files under `docs/`: `git diff "$(git merge-base <base> HEAD)"`, and every untracked file that `git status --porcelain` lists.
3. For each changed source file, read the whole text of every technical doc that lists it, and compare the doc's statements with the changed code. A doc edit that does not state the changed behavior is a finding, even though the doc check passes it.

## 4. Minimization

1. Read the rules of the dooku-minimize-code skill:
   - Claude Code: `.claude/skills/dooku-minimize-code/SKILL.md`
   - Codex: `.agents/skills/dooku-minimize-code/SKILL.md`
2. Read the change: `git diff "$(git merge-base <base> HEAD)"`, and every untracked file that `git status --porcelain` lists. Skip files under `docs/`.
3. Compare the added and changed code with each rule of that skill. A finding is code that the task works without: an abstraction with one caller, an option nobody asked for, handling for a state that cannot occur, a fallback that was not requested, a new function that repeats an existing one, a change outside the lines the task requires.
4. Do not report code that `AGENTS.md`, a file under `docs/standards/` or a doc under `docs/` requires. Do not report style.

## Report

Give four sections, in this order:

- Doc check: passed, or the output of the failing command.
- Ownership audit: the findings, or "No findings".
- Doc comparison: one entry per finding with the file, the line number, the number of the check it fails, the doc statement or "none exists", and the exact text that would fix it. Write "No findings" when there are none.
- Minimization: one line per finding with the file, the line number, the rule it breaks, and what to remove or what to call in its place. Write "No findings" when there are none.
