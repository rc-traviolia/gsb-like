# Price parser

Implements: `PRC-003`, `PRC-004`, `PRC-005`, `PRC-009`

## Responsibility

Turns text into prices.

## Location

- `src/parse.js`

## Behavior

The text is split at line feeds and each line is trimmed. Blank lines are skipped (PRC-005). A line is an optional `+` or `-`, one or more digits, and optionally `.` with 1 to 4 digits (PRC-003). Prices were previously limited to 2 decimal places. Each price is returned as a BigInt count of 1/10000.

For any other line, parsing stops with the error `Invalid price: <line>`, where `<line>` is the trimmed line (PRC-004).
