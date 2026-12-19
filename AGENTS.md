## General Instructions
- No mannered prose
- Use first principles to avoid indirect or ambiguous wording at all times

## Code generation
- Apply the dooku-minimize-code skill to every task that writes or changes code. Do this without being asked.
- Load it through the skill tool. If the skill tool cannot load it, read the file directly:
    - Claude Code: `.claude/skills/dooku-minimize-code/SKILL.md`
    - Codex: `.agents/skills/dooku-minimize-code/SKILL.md`
- Every skill has two files with the same body, one under `.claude/skills/` and one under `.agents/skills/`. When one is edited, make the same edit to the other.
- The dooku-review skill is optional. It runs the doc check, audits which docs own which files, compares the docs with the code change, and reports code the task works without. Run it only when the user asks for it.

## Docs
- `docs/` is the complete description of the current software. An agent given only `docs/` from a branch must be able to rebuild that branch's software with no other input and without reading git history. Read `docs/environment.md` first, then `docs/business/`, then `docs/technical/`. The Dependencies section of each technical doc names the components it needs, which gives the order to build them in.
- `docs/business/<capability>.md` describes one business capability for a non-technical reader: actors, business rules, acceptance criteria. It gives the exact value of every business quantity: amounts, limits, thresholds, rounding, dates, time zones, ordering. It contains no implementation terms.
- `docs/technical/<component>.md` describes one component for a technical reader: interfaces, data model, algorithms, error handling, configuration. It gives every exact technical response: message text, status and exit codes, output streams, data formats. It cites the business rule IDs it implements.
- `docs/contracts/` holds exact machine-readable definitions: API schemas, DDL, message formats. Docs reference these files and do not restate them in prose.
- `docs/environment.md` holds the source folders, toolchain versions, external systems, and the build, run, test and verify commands.
- `docs/standards/` holds standards that people write and the agent follows, such as required and prohibited libraries. A standard applies only to the language or platform it names. Before writing code, read every standard that applies to the language and platform of that code, and follow it. Do not change any file in `docs/standards/`.
- Which libraries the code uses, and their versions, are implementation choices. The docs do not record them, apart from what `docs/standards/` requires or prohibits. A rebuild is correct when the software behaves identically.
- Another team provides the build and deployment workflows under `.github/workflows/`. Do not change them. `.github/workflows/doc-check.yml` belongs to this workflow and is not one of theirs. The docs do not describe the files under `.github/`, and a rebuild keeps them as they are.
- `README.md` in the repository root holds a one-paragraph summary of the software. Write it generally enough that ordinary code changes do not require editing it. `docs/` does not repeat it.

## Rules for every change
- Before changing code, read the docs that cover the behavior being changed.
- Update the docs first, then change the code to match them. Put both in the same commit.
- Write docs in the present tense. State what the software does now. Do not write "previously", "formerly", "no longer", "changed to", or version markers such as "as of v2".
- Edit in place. When behavior changes, rewrite the statements that describe it. When code is deleted, delete the doc text that describes it. Do not append text that describes the change.
- State rationale as a current constraint: "Totals use decimal arithmetic because binary floats produce rounding errors on invoices." Do not narrate how the decision was reached.
- Do not record the history of a doc in the doc. Git holds it.
- Every change to a source file changes the text of the technical doc that lists it. A bug fix adds or corrects the statement that specifies the fixed behavior: the exact value, input, ordering or error response.
- If a code change alters no behavior that a doc can state, such as renaming a local variable, do not make a filler edit and do not skip the check. Tell the user which files fail and why. Only a person skips the check, with `git commit --no-verify` for a commit and the label `skip-doc-check` for a pull request.
- For a new capability or component, copy the matching `TEMPLATE.md`.
- Each business rule has a stable ID: the capability prefix and a number, such as `ORD-012`. IDs are never reused. The prefix is declared on the business doc's `ID prefix:` line.
- Every rule is listed on the `Implements:` line of the technical doc that implements it.
- Before finishing, check each behavior the change introduces or alters: could an agent that has never seen the code implement it identically from the docs? If it would have to guess a value, a format, an ordering or an error response, add the missing statement.

## Definition of done
A task that changed files is done when all of these are true:
- The Verify command in `docs/environment.md` exits 0. Run it after the last edit to a file outside `docs/`. A task that changed only files under `docs/` does not need it.
- `bash .githooks/check-docs.sh tree`, which checks the working tree, exits 0.
- The final message lists each command that ran and its result, and each check that did not run and the reason.

If a command fails, fix the cause when your change caused it. Do not delete, skip or weaken a test to make it pass. Do not change the doc check script or its workflow to make a check pass. If the failure exists without your change, do not fix it; report it. If a command cannot pass or cannot run, say that the task is not done and why.

If `docs/environment.md` has no Verify command, run its Build and Test commands and tell the user that Verify is missing.

## Ownership
- Every file in the repository is listed in the `## Location` section of the doc that describes it. Agent instructions and tooling are exempt: `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`, `.gitattributes`, and everything under `.githooks/`, `.claude/`, `.codex/`, `.agents/`, `.github/` and `docs/`.
- The section has one bullet per path, with the path in backticks: ``- `src/pricing/` ``. A path owns the file it names and everything under it. `*` is a wildcard.
- Source files belong in the Location of a technical doc. Build, dependency, test and other project files belong in the Location of `docs/environment.md`.
- The `## Source` section of `docs/environment.md` lists every folder that holds source code, in the same format. Add a new source folder to it in the same change that creates the folder. Do not remove a path while the folder holds source code.

## Enforcement
- `.githooks/check-docs.sh` checks every changed file that is not exempt:
    - a doc must list the file's path in its Location section
    - when the Location section of a doc other than `docs/environment.md` lists the file, the text of that doc must change, and whitespace does not count. If several docs list it, a change to one of them is enough
    - a file listed only in `docs/environment.md` needs no doc change, but it fails when it is under a path in the Source section, or when that section lists no path
- It also checks rule IDs across the whole repository:
    - every rule is on a technical doc's `Implements:` line
    - every ID on an `Implements:` line is defined in a business doc
    - a business doc with rules has an `ID prefix:` line above them
- `bash .githooks/check-docs.sh audit` checks every file in the repository, changed or not. It reports files that no doc lists, files under a Source path that no technical doc lists, files that several technical docs list, paths under `docs/contracts/` that a doc names and that do not exist, and the rule ID failures above. Its findings are advisory and block nothing. The dooku-review skill runs it.
- It runs as a git pre-commit hook, which checks the staged files and refuses the commit when a check fails.
- If `bash .githooks/check-docs.sh tree` reports a file that you did not change in this session, do not edit that file or its doc; tell the user which files fail.
- On Windows, run these commands with Git Bash. If `bash` fails to start or starts WSL, use `C:\Program Files\Git\bin\bash.exe`.
- Enable the git hook once per clone: `git config core.hooksPath .githooks`
- `.github/workflows/doc-check.yml` runs the same checks on every pull request, comparing the branch with its base: `bash .githooks/check-docs.sh base <commit>`. It runs the base branch's copy of the script, so a change to the script takes effect after it is merged. A pull request with the label `skip-doc-check` skips it; only a person adds that label.
- `.github/instructions/doc-review.instructions.md` tells GitHub Copilot code review and the dooku-review skill how to compare a code change with the docs. Changes to the review checks go in that file.
