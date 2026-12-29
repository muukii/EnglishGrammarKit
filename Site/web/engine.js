// wasmになったSwiftを読み込んで、呼べるようにする。文法のことは、ここにも画面にも書かない。

const encoder = new TextEncoder();
const decoder = new TextDecoder();
const NOT_SUPPORTED = 52;

/** Swiftの標準ライブラリが求めるWASIのうち、使うものだけ。ファイルや引数は何もないと答える。 */
function wasi(memory) {
  const view = () => new DataView(memory().buffer);
  const none = (count, size) => {
    view().setUint32(count, 0, true);
    view().setUint32(size, 0, true);
    return 0;
  };
  return {
    args_sizes_get: none,
    args_get: () => 0,
    environ_sizes_get: none,
    environ_get: () => 0,
    clock_time_get(_id, _precision, time) {
      view().setBigUint64(time, BigInt(Math.round(performance.now() * 1e6)), true);
      return 0;
    },
    random_get(start, length) {
      crypto.getRandomValues(new Uint8Array(memory().buffer, start, length));
      return 0;
    },
    // Swiftが止まるときの説明が、ここを通る。
    fd_write(_file, vectors, count, written) {
      let text = "", total = 0;
      for (let index = 0; index < count; index++) {
        const start = view().getUint32(vectors + index * 8, true);
        const length = view().getUint32(vectors + index * 8 + 4, true);
        text += decoder.decode(new Uint8Array(memory().buffer, start, length));
        total += length;
      }
      view().setUint32(written, total, true);
      console.error(text);
      return 0;
    },
    proc_exit(code) {
      throw new Error(`Swift exited with ${code}`);
    },
  };
}

async function compile(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`${url}: ${response.status}`);
  // 種類を正しく返さないサーバーでは、全部読んでからコンパイルする。
  if ((response.headers.get("Content-Type") ?? "").startsWith("application/wasm")) return WebAssembly.compileStreaming(response);
  return WebAssembly.compile(await response.arrayBuffer());
}

export async function load(url) {
  const module = await compile(url);
  let instance;
  const system = wasi(() => instance.exports.memory);
  const imports = {};
  for (const { module: from, name } of WebAssembly.Module.imports(module)) {
    (imports[from] ??= {})[name] = system[name] ?? (() => NOT_SUPPORTED);
  }
  instance = await WebAssembly.instantiate(module, imports);
  const swift = instance.exports;
  swift._initialize();

  const read = (start) => JSON.parse(decoder.decode(new Uint8Array(swift.memory.buffer, start, swift.site_answer_length())));
  return {
    catalog: () => read(swift.site_catalog()),
    evaluate(query) {
      const bytes = encoder.encode(query);
      const start = swift.site_allocate(bytes.length);
      new Uint8Array(swift.memory.buffer, start, bytes.length).set(bytes);
      return read(swift.site_evaluate(start, bytes.length));
    },
  };
}
