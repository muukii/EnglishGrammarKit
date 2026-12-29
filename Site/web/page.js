// 画面。選んだものをSwiftに渡し、返ってきたものを並べるだけで、文法の判断はしない。
import { load } from "./engine.js";

const $ = (id) => document.getElementById(id);

/** 要素を作る。文字はすべてテキストとして入れる。 */
function make(tag, properties = {}, ...children) {
  const element = document.createElement(tag);
  const { data, ...rest } = properties;
  for (const [name, value] of Object.entries(rest)) {
    if (name in element && !name.startsWith("aria-")) element[name] = value;
    else element.setAttribute(name, value);
  }
  Object.assign(element.dataset, data);
  element.append(...children);
  return element;
}

let swift, catalog;
let answer; // 今の文についての、Swiftの答え
let slot = "verb"; // 替えようとしている場所
let node = null; // 見ている語。木の番号

const slotNamed = (id) => catalog.slots.find((each) => each.id === id);

// MARK: 選ぶ

function show(query, { remember = true, goToMistake = false } = {}) {
  answer = swift.evaluate(query);
  node = null;
  if (!answer.slots.some((each) => each.id === slot)) slot = "verb";
  if (goToMistake && answer.rejection) slot = answer.rejection.slot;
  if (remember) history.replaceState(null, "", `#${encodeURI(answer.query)}`);
  draw();
}

function choose(id, index) {
  const selected = Object.fromEntries(answer.query.split("&").filter(Boolean).map((pair) => pair.split(/=(.*)/s)));
  selected[id] = slotNamed(id).choices[index].id;
  keepingFocus(() => show(Object.entries(selected).map((pair) => pair.join("=")).join("&")));
}

// MARK: 描く

function draw() {
  drawSentence();
  drawCode();
  drawParts();
  drawTree();
  $("type").replaceChildren(answer.type ? unfold(answer.type) : empty("コンパイルできないので、型はありません。"));
}

const empty = (text) => make("span", { className: "empty" }, text);

function drawSentence() {
  const { rejection, tokens, text } = answer;
  if (rejection) {
    const reason = `${rejection.type} は ${rejection.rule} に準拠していません`;
    $("answer").replaceChildren(
      make("div", { className: "wrong" },
        make("strong", {}, "コンパイルできません"),
        make("p", {}, rejection.message ?? reason),
        ...(rejection.message ? [make("small", {}, reason)] : []),
        make("button", { type: "button", onclick: () => pick(rejection.slot) }, `${slotNamed(rejection.slot).title}を替える`)));
    $("relation").textContent = "";
    return;
  }
  const tree = nodes();
  const current = tree.get(node);
  const sentence = make("p", { id: "sentence", className: current ? "focused" : "", lang: "en" });
  // Swiftの数え方（1文字ずつ）に合わせて切る。
  const characters = [...text];
  let end = 0;
  for (const token of tokens) {
    sentence.append(characters.slice(end, token.start).join(""));
    const role = token.node === node ? "word" : token.node === current?.parent ? "head" : "";
    sentence.append(
      make("button", { type: "button", className: role, "aria-pressed": String(token.node === node), onclick: () => look(token.node) }, token.text));
    end = token.end;
  }
  sentence.append(characters.slice(end).join(""));
  $("answer").replaceChildren(sentence);
  $("relation").textContent = current ? `${current.text}: ${current.note}` : "単語を押すと、どこにかかるかが出ます。";
}

function drawCode() {
  const wrong = answer.rejection?.slot;
  $("code").replaceChildren(
    ...answer.code.map(({ indent, pieces }) =>
      make("div", { className: "line" }, "  ".repeat(indent),
        ...pieces.map((piece, index) =>
          piece.slot
            ? make("button", {
                type: "button", className: `${piece.slot === wrong ? "bad" : ""} ${touches(pieces[index - 1]) ? "next" : ""}`.trim(), "aria-pressed": String(piece.slot === slot),
                title: `${slotNamed(piece.slot).title}を替える`, onclick: () => pick(piece.slot),
              }, piece.text)
            : piece.text))));
}

/** すぐ前の部品と、間が空いていないか。 */
const touches = (previous) => previous && !previous.text.endsWith(" ");

function drawParts() {
  $("slots").replaceChildren(
    ...answer.slots.map(({ id, selected }) => {
      const { title, choices } = slotNamed(id);
      const isSet = choices[0].id !== "なし" || selected !== 0;
      const className = [isSet ? "" : "unset", id === answer.rejection?.slot ? "bad" : ""].join(" ").trim();
      return make("button", { type: "button", className, "aria-pressed": String(id === slot), onclick: () => pick(id) },
        make("small", {}, title), make("b", {}, choices[selected].label));
    }));

  const { title, choices } = slotNamed(slot);
  const { selected, fits } = answer.slots.find(({ id }) => id === slot);
  $("choices").setAttribute("aria-label", title);
  $("choices").replaceChildren(
    ...choices.map(({ label, note }, index) =>
      make("button", {
        type: "button", className: fits[index] ? "" : "misfit", "aria-pressed": String(index === selected), onclick: () => choose(slot, index),
      }, make("b", {}, label), make("small", {}, note, ...(fits[index] ? [] : [make("span", { className: "unseen" }, "（合いません）")])))),
    ...(fits.every(Boolean) ? [] : [make("p", {}, legend(fits))]));
}

function legend(fits) {
  if (fits.some(Boolean)) return "点線は、今の文に合わない部品です。選ぶと、理由が出ます。";
  return `ここだけを替えても、文になりません。先に「${slotNamed(answer.rejection.slot).title}」を替えます。`;
}

function drawTree() {
  if (!answer.tree) return $("tree").replaceChildren(empty("コンパイルできないので、木はありません。"));
  const all = nodes();
  const branch = (item) => {
    const referent = all.get(item.referent);
    return make("li", {},
      make("button", { type: "button", className: item.spoken ? "" : "unspoken", "aria-pressed": String(item.id === node), onclick: () => look(item.id) },
        make("b", { lang: "en" }, item.text),
        make("small", {}, item.note + (referent ? `（＝${referent.text}）` : ""))),
      ...(item.children.length ? [make("ul", {}, ...item.children.map(branch))] : []));
  };
  $("tree").replaceChildren(make("ul", {}, branch(answer.tree)));
}

/** 番号から語を引く表。`parent` は、かかる先。 */
function nodes() {
  const all = new Map();
  const visit = (item, parent) => {
    all.set(item.id, { ...item, parent });
    item.children.forEach((child) => visit(child, item.id));
  };
  if (answer.tree) visit(answer.tree, null);
  return all;
}

/** `A<B<C>, D>` を、長いところだけ行を分けて書く。 */
function unfold(type, indent = 0) {
  const open = type.indexOf("<");
  if (open < 0 || type.length + indent * 2 <= 44) return type;
  const parts = [];
  let depth = 0, start = open + 1;
  for (let index = open + 1; index < type.length - 1; index++) {
    if (type[index] === "<") depth++;
    else if (type[index] === ">") depth--;
    else if (type[index] === "," && depth === 0) {
      parts.push(type.slice(start, index).trim());
      start = index + 1;
    }
  }
  parts.push(type.slice(start, -1).trim());
  const pad = "  ".repeat(indent + 1);
  return `${type.slice(0, open)}<\n${parts.map((part) => pad + unfold(part, indent + 1)).join(",\n")}>`;
}

/** 描き直しても、押したボタンにキーボードの位置を残す。 */
function keepingFocus(redraw) {
  const box = document.activeElement?.closest("#slots, #choices, #code, #tree, #answer");
  const index = box ? [...box.querySelectorAll("button")].indexOf(document.activeElement) : -1;
  redraw();
  if (index >= 0) box.querySelectorAll("button")[index]?.focus({ preventScroll: true });
}

function pick(id) {
  slot = id;
  keepingFocus(() => { drawCode(); drawParts(); });
}

function look(id) {
  node = node === id ? null : id;
  keepingFocus(() => { drawSentence(); drawTree(); });
}

// MARK: 始める

try {
  swift = await load("GrammarSite.wasm");
  catalog = swift.catalog();
  $("examples").append(
    ...catalog.examples.map(({ title, query }) => make("button", { type: "button", onclick: () => show(query, { goToMistake: true }) }, title)));
  const fromAddress = () => decodeURI(location.hash.slice(1));
  show(fromAddress() || catalog.examples[0].query, { goToMistake: true });
  addEventListener("hashchange", () => show(fromAddress(), { remember: false, goToMistake: true }));
  $("loading").hidden = true;
  document.querySelector("main").hidden = false;
} catch (error) {
  console.error(error);
  $("loading").textContent = "読み込めませんでした。ページを読み込み直すか、新しいブラウザで開いてください。";
}
