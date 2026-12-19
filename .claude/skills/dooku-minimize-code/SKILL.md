---
name: dooku-minimize-code
description: Write only the minimum code required to perform the task, within the repository's instructions and standards. Use on every task in this repository that writes or changes code.
---

Write the smallest amount of code that correctly performs the task. This applies to every task in this repository that writes or changes code, and stays in effect for the whole task.

"Minimum" means the fewest lines, files, and constructs a reader has to understand. It does not mean minification: keep readable names, normal formatting, and the repository's style.

## Precedence

Repository instructions and standards win over brevity. Read the applicable AGENTS.md files, contributor docs, and lint/format configuration, and look at how neighboring code is written. If the repository requires something (tests, types, docstrings, error handling patterns, file layout), write it, in the shortest form that satisfies the requirement.  

## Rules

- Before writing, look for existing code that already does the job: a function in the repository, the standard library, or a dependency that is already installed. Call it instead of writing a new one.
- Change existing code in place rather than adding a parallel path. Prefer deleting code to adding it when both solve the task.
- Write only what the task needs now. Do not add:
  - abstractions, helpers, or wrappers with a single caller
  - configuration options, parameters, or flags nobody asked for
  - handling for inputs or states that cannot occur
  - fallbacks, retries, or backward-compatibility shims that were not requested
  - logging, metrics, or comments beyond what the repository requires
  - tests, docs, or types beyond what the repository requires or the user asked for
  - new dependencies, when a few lines of code do the same thing
- Do not refactor, rename, or reformat code outside the lines the task requires.
- Do not trade correctness for size. Handle the errors and edge cases that can actually occur for this task.

## Before finishing

Reread the diff and remove every line the task works without. Then report what you changed, and name anything you left out on purpose that the user might have expected.
