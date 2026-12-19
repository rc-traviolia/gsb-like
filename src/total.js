const PLACES = 3;

// prices are BigInt counts of 1/10000.
function totalPrices(prices) {
  const sum = prices.reduce((a, b) => a + b, 0n);
  const step = 10n ** BigInt(4 - PLACES);
  const rounded = ((sum < 0n ? -sum : sum) + step / 2n) / step;
  const digits = String(rounded).padStart(PLACES + 1, '0');
  return `${sum < 0n && rounded !== 0n ? '-' : ''}${digits.slice(0, -PLACES)}.${digits.slice(-PLACES)}`;
}
module.exports = { totalPrices };
