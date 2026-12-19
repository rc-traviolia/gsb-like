# Command line

## Responsibility

Connects the price source, the parser, the total and the report.

## Location

- `src/cli.js`

## Behavior

Command: `node src/cli.js <file-or-url>`. On success it writes the report line to standard output and exits with code 0.

With any number of arguments other than one, it writes `Usage: node src/cli.js <file-or-url>` to standard error and exits with code 2. For any other error, it writes the error message to standard error and exits with code 1.
