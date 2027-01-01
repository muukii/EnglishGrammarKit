// 出来上がったサイトを、本物のブラウザで開いて確かめる。
//
//     node Site/Scripts/check-browser.mjs <site directory> <answers.jsonl> <single file> [screenshot directory]
//
// 1. wasmの答えが、Linuxで動かした同じSwiftの答え（site-tool answers）と同じか
// 2. 画面で部品を替えると、英文と、間違いの説明が変わるか
// 3. スマートフォンの幅で、横にはみ出さないか
// 4. 1つのHTMLにまとめたものも、ファイルから直接開いて動くか
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { extname, join } from "node:path";
import { pathToFileURL } from "node:url";
import { chromium } from "playwright-core";

const [site, answersPath, singleFile, pictures] = process.argv.slice(2);
const types = { ".html": "text/html", ".css": "text/css", ".js": "text/javascript", ".wasm": "application/wasm" };
const server = createServer(async (request, response) => {
  const path = new URL(request.url, "http://localhost").pathname;
  try {
    const file = path === "/" ? "index.html" : path.slice(1);
    const body = await readFile(join(site, file));
    response.setHeader("Content-Type", types[extname(file)] ?? "application/octet-stream");
    response.end(body);
  } catch {
    response.writeHead(404).end();
  }
});
await new Promise((resolve) => server.listen(0, resolve));
const address = `http://localhost:${server.address().port}/`;

let failed = false;
function expect(name, actual, expected) {
  const same = actual === expected;
  failed ||= !same;
  console.log(`${same ? "✔" : "✘"} ${name}: ${actual}${same ? "" : `\n    expected: ${expected}`}`);
}

const browser = await chromium.launch({ channel: "chrome" });
const page = await browser.newPage({ viewport: { width: 1200, height: 900 } });
const problems = [];
page.on("pageerror", (error) => problems.push(error.message));
page.on("console", (message) => message.type() === "error" && problems.push(message.text()));

const started = performance.now();
await page.goto(address);
await page.locator("#sentence").waitFor();
console.log(`  shown after ${Math.round(performance.now() - started)} ms`);
expect("first sentence", await page.locator("#sentence").textContent(), "She quickly picked up the old phone that he left.");

// 1
const answers = (await readFile(answersPath, "utf8")).trim().split("\n");
const comparison = await page.evaluate(async (answers) => {
  const { load } = await import("./engine.js");
  const swift = await load("GrammarSite.wasm");
  const times = [], differences = [];
  for (const line of answers) {
    const expected = JSON.parse(line);
    const start = performance.now();
    const actual = swift.evaluate(expected.query);
    times.push(performance.now() - start);
    if (JSON.stringify(actual) !== JSON.stringify(expected)) differences.push(expected.query);
  }
  times.sort((a, b) => a - b);
  return { differences, median: times[times.length >> 1], slowest: times.at(-1) };
}, answers);
expect(`wasm and Linux give the same ${answers.length} answers, differences`, comparison.differences.length, 0);
comparison.differences.slice(0, 5).forEach((query) => console.log(`    ${query}`));
console.log(`  one answer takes ${comparison.median.toFixed(1)} ms, at most ${comparison.slowest.toFixed(1)} ms`);

// 2
const pick = async (slot, choice) => {
  await page.locator("#slots button", { has: page.locator("small", { hasText: new RegExp(`^${slot}$`) }) }).click();
  await page.locator("#choices button", { has: page.locator("b").getByText(choice, { exact: true }) }).click();
};
await pick("動詞", "Buy");
for (const list of ["#slots", "#choices"]) {
  const selected = page.locator(`${list} [aria-pressed=true]`);
  await selected.hover();
  const [background, ink] = await selected.evaluate((button) => [getComputedStyle(button).backgroundColor, getComputedStyle(document.body).color]);
  expect(`the selected part in ${list} stays dark under the pointer`, background, ink);
}
await pick("後ろの説明", "なし");
await pick("限定詞", "A");
expect("after changing parts", await page.locator("#sentence").textContent(), "She quickly bought an old phone.");
await page.locator("#sentence button", { hasText: "old" }).click();
expect("what a word affects", await page.locator("#relation").textContent(), "old: どんな phone か");
await pick("限定詞", "Many");
expect("a mistake", await page.locator(".wrong p").textContent(), "many の後ろは複数形です。先に .plural() を付けます");
const link = page.url();
await page.reload();
expect("the link keeps the sentence", await page.locator(".wrong p").textContent(), "many の後ろは複数形です。先に .plural() を付けます");
expect("the address after reloading", page.url(), link);
await page.goto(`${address}#subject=I`);
await page.reload();
expect("a link where every part is the first choice", await page.locator("#sentence").textContent(), "I sleep.");
await page.locator("#choices button", { hasText: "Go" }).focus();
await page.keyboard.press("Enter");
expect("the keyboard stays on the choice", await page.evaluate(() => document.activeElement.querySelector("b")?.textContent), "Go");
expect("the address of that choice", decodeURI(new URL(page.url()).hash), "#subject=I&verb=Go");

// 3
for (const example of await page.locator("#examples button").allTextContents()) {
  await page.setViewportSize({ width: 360, height: 800 });
  await page.getByRole("button", { name: example, exact: true }).click();
  expect(`fits 360 px, ${example}`, await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), true);
  if (pictures) await page.screenshot({ path: join(pictures, `${example.replace(/\W+/g, "-")}.png`), fullPage: true });
}

// 4
await page.goto(pathToFileURL(singleFile).href);
await page.locator("#sentence").waitFor();
await pick("時制", "なし");
expect("the single file", await page.locator("#sentence").textContent(), "She quickly picks up the old phone that he left.");

problems.forEach((problem) => console.log(`✘ ${problem}`));
await browser.close();
server.close();
process.exit(failed || problems.length ? 1 : 0);
