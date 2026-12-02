const {readFileSync} = require("fs");

const file = readFileSync("./input", "utf-8");

const lines = file.trimEnd().split('\n');

const nums = lines.map(Number);
const store = {};

for(let i = 0; i < lines.length; i++) {
  const n = nums[i];
  if (!Object.hasOwn(store, n)) {
    store[n] = 1;
  } else {
    store[n]++;
  }
}

const list = Object.entries(store)
  .sort(
    ([v1, c1], [v2, c2]) => c2 - c1
  )
  .map(([v1, ]) => v1)
  .slice(0, 3);

console.log(list.reduce((a, b) => a * b));

const list2 = Object.entries(store)
  .sort(
    ([v1, c1], [v2, c2]) => c1 - c2
  )
  .map(([v1, ]) => v1)
  .slice(0, 3);

console.log(list2.reduce((a, b) => a * b));
