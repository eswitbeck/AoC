const validLength = (str, i, len) => {
  const c = str[i];
  for (let k = i; k >= 0; k-=len) {
    if ("?" !== c && "?" !== str[k] && str[k] !== c) {
      return false;
    }
  }
  return true;
}

const minPatternLength = (str) => {
  // valids[i][j] = str[i] valid at len j
  const valids = [];
  for (let i = str.length - 1; i >= 0; i--) {
    valids[i] = [];
    for (let len = i+1; len > 0; len--) {
      valids[i][len] = len >= str.length ||
        ((valids[i+1]?.[len] ?? true) && validLength(str, i, len));
    }
  }

  // the minimum length such that the length works for every i in string
  for (let len = 1; len <= str.length; len++) {
    const satisfies = valids.map(l => l[len] ?? true).every(x => x);
    if (satisfies) return len;
  }
}

const {readFileSync} = require("fs");

const file = readFileSync("./input", "utf-8");

const lines = file.trimEnd().split('\n');

const sum = lines.reduce((acc, p) => minPatternLength(p) + acc, 0)

console.log("Part 1:", sum);
console.log("Part 2:", minPatternLength(lines.join("")));
