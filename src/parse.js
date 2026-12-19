// Returns the prices in text as BigInt counts of 1/10000.
function parsePrices(text) {
  const lines = text.split('\n').map((line) => line.trim()).filter((line) => line !== '');
  return lines.map((line) => {
    const match = /^([+-]?)(\d+)(?:\.(\d{1,4}))?$/.exec(line);
    if (!match) throw new Error(`Invalid price: ${line}`);
    const units = BigInt(match[2] + (match[3] || '').padEnd(4, '0'));
    return match[1] === '-' ? -units : units;
  });
}
module.exports = { parsePrices };
