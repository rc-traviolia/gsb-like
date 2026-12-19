# Price list total

ID prefix: `PRC`

## Purpose

Gives the number of prices in a list and their total.

## Actors

A person who has a list of prices and needs the total.

## Rules

| ID | Rule |
|---|---|
| PRC-001 | The total is the sum of the unrounded prices. Only the total is rounded. |
| PRC-002 | The total is rounded to 2 decimal places. A total exactly halfway between two values rounds away from zero. |
| PRC-003 | A price is a whole number or a decimal number with at most 4 decimal places. It can be negative. |
| PRC-004 | If `parsePrices` finds a line that is not a price, the whole list is rejected and no total is given. |
| PRC-005 | Blank lines are ignored and are not counted. |

## Acceptance criteria

| Rule ID | Given | When | Then |
|---|---|---|---|
| PRC-001 | Prices 1.25, 2.50 and -0.25 | The total is requested | The count is 3 and the total is 3.50 |
| PRC-002 | Price 1.005 | The total is requested | The total is 1.01 |
| PRC-002 | Price -1.005 | The total is requested | The total is -1.01 |
| PRC-003 | Price 1.23456 | The total is requested | The list is rejected |
| PRC-004 | Lines 1 and abc | The total is requested | The list is rejected |
| PRC-005 | A blank line, 5 and a blank line | The total is requested | The count is 1 and the total is 5.00 |

## Out of scope

Currencies, quantities, taxes and discounts.
