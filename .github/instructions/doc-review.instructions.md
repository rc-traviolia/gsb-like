---
applyTo: "**"
excludeAgent: "cloud-agent"
---

# Doc review

`docs/` must be the complete description of the current software: an agent given only `docs/` must be able to rebuild the software without the code and without git history. Review every pull request against that requirement. Report each finding as a comment on the line it concerns.

Each doc under `docs/` lists the source paths it describes in its `## Location` section. For each changed source file, find the doc whose Location covers it and read that whole doc, including the parts the pull request does not change.

## Checks

1. Wrong doc. A changed source file's behavior is described in a different doc from the one whose Location covers it, or the pull request edits a doc unrelated to the code it changes.
2. Missing statement. The diff adds or alters a behavior and no doc statement specifies it. Check every literal value in the diff: counts, limits, timeouts, retry counts, rounding, ordering, formats, default values, error codes and error text. A statement that names the behavior without its values is missing the values. Example: the code retries 3 times with a 30-second timeout and the doc says "retries on failure".
3. Contradiction. A doc statement and the code disagree. Example: the code rounds to 2 decimal places and the doc says 3. Quote the doc statement and the code line.
4. Stale statement. The diff removes or disables a behavior and a doc statement still describes it. This includes paths in a Location section that no longer exist.
5. Filler edit. The pull request edits the doc that covers a changed source file, but the edit says nothing about the behavior that the diff changes.
6. Historical wording. A doc statement describes a change instead of the current state: "previously", "formerly", "no longer", "changed to", "new", or a version marker such as "as of v2".
7. Business and technical mismatch. A technical doc cites a business rule ID that does not exist in `docs/business/`, or a business rule changed and the technical doc that implements it did not.
8. Implementation terms in a business doc. A file under `docs/business/` names a class, function, table, endpoint, library or file path.
9. Undeclared source. A source file is listed only in `docs/environment.md`, or is not under any path in the `## Source` section of that file, or the pull request removes a path from that section while the folder still holds source code.

## Reporting

- For each finding, state which check it fails, quote the doc statement or say that none exists, and state the exact text that would fix it.
- Do not comment on a doc statement that matches the code.
- Do not review code style under this file. These checks concern only agreement between the code and the docs.
