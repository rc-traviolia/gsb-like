# Environment

## Location

Build, dependency, test and other project files that no technical doc owns. One bullet per path, path in backticks.

- `test/`
- `lib/`

## Source

Every folder or file that holds source code. One bullet per path, path in backticks. The doc check requires each changed file under these paths to be listed in a technical doc.

- `src/`

## Toolchain

| Tool | Version |
|---|---|
| Node.js | 22 |

## External systems

| System | Purpose | How to reach it |
|---|---|---|

## Commands

Verify is one command that builds the software and runs every automated check a change must pass. It exits 0 only when all of them pass.

| Action | Command |
|---|---|
| Build | None |
| Run | `node src/cli.js prices.txt` |
| Test | `node --test test/prices.test.js` |
| Verify | `node --test test/prices.test.js` |
