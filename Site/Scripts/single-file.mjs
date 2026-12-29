// サイトを、ダブルクリックで開ける1つのHTMLにまとめる。公開する前に、手元で見るため。
//
//     node Site/Scripts/single-file.mjs <site directory> <output.html>
import { readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";

const [site, output] = process.argv.slice(2);
const read = (name, encoding = "utf8") => readFile(join(site, name), encoding);

/** ちょうど1か所を置き換える。見つからなければ、元のファイルが変わったということ。 */
function replace(text, from, to) {
  if (text.split(from).length !== 2) throw new Error(`expected once: ${from}`);
  return text.replace(from, () => to);
}

const engine = replace(await read("engine.js"), "export async function load", "async function load");
let page = replace(await read("page.js"), 'import { load } from "./engine.js";', engine);
page = replace(page, 'load("GrammarSite.wasm")', `load("data:application/wasm;base64,${await read("GrammarSite.wasm", "base64")}")`);

let html = await read("index.html");
html = replace(html, '<link rel="stylesheet" href="style.css">', `<style>\n${await read("style.css")}</style>`);
html = replace(html, '<link rel="preload" href="GrammarSite.wasm" as="fetch" type="application/wasm" crossorigin>\n', "");
html = replace(html, '<script type="module" src="page.js"></script>', `<script type="module">\n${page}</script>`);
await writeFile(output, html);
