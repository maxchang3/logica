#!/usr/bin/env node
import { execFileSync } from "node:child_process";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { join } from "node:path";

const root = fileURLToPath(new URL("../", import.meta.url));
const source = join(root, "examples/previews.typ");
const assets = join(root, "assets");
const typst = (args) => execFileSync("typst", args, { cwd: root, encoding: "utf8" });
const names = JSON.parse(typst([
  "eval", "query(<previews>).first().value", "--in", source, "--root", root,
]));
const style = `<style>
  :root { color: #000000; }
  @media (prefers-color-scheme: dark) {
    :root { color: #f0f6fc; }
  }
</style>`;

mkdirSync(assets, { recursive: true });
for (const name of names) {
  const output = join(assets, `${name}.svg`);
  typst(["compile", "--root", root, "--input", `preview=${name}`, source, output]);
  const svg = readFileSync(output, "utf8")
    .replaceAll('fill="#000000"', 'fill="currentColor"')
    .replaceAll('stroke="#000000"', 'stroke="currentColor"')
    .replace(/(<svg\b[^>]*>)/, `$1${style}`);
  writeFileSync(output, svg);
  console.log(`Rendered assets/${name}.svg`);
}
