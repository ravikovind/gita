// scaling/trim.mjs
import fs from "node:fs/promises";
import path from "node:path";

const [input, outDir] = process.argv.slice(2);
if (!input || !outDir) {
  console.error("usage: node trim.mjs <input.json> <outputDir>");
  process.exit(1);
}

const output = path.join(outDir, path.basename(input));
if (path.resolve(input) === path.resolve(output)) {
  console.error("refusing to overwrite the input");
  process.exit(1);
}

const data = JSON.parse(await fs.readFile(input, "utf8"));
const chapters = Array.isArray(data) ? data : data?.chapters;
if (!Array.isArray(chapters)) {
  throw new Error('expected an array or { "chapters": [...] }');
}

await fs.mkdir(outDir, { recursive: true });
await fs.writeFile(output, JSON.stringify(chapters.slice(0, 1), null, 2));
console.log(`wrote ${output}`);
