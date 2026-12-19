# Total

Implements: `PRC-001`, `PRC-002`

## Responsibility

Adds prices and formats the total. The total follows the count after a `;`.

## Location

- `src/total.js`

## Behavior

Adds the BigInt prices (PRC-001) and rounds the sum to 2 decimal places, with halves rounded away from zero (PRC-002). The result has exactly 2 decimal digits, a `.` separator, and a leading `-` only when the rounded total is below zero.
