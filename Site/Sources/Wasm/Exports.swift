import SentenceBuilder

// ブラウザから呼ぶ関数。文字列はUTF-8のバイト列で、wasmのメモリを通してやり取りします。
// 使う側は web/engine.js です。

@main struct Main {
  /// 使いません。wasmは、関数を呼ばれるのを待つ形（reactor）で作ります。
  static func main() {}
}

private nonisolated(unsafe) var answer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 0)

/// 答えを、次に呼ばれるまで残る場所に置きます。
private func reply(_ text: String) -> UnsafeMutableRawPointer {
  answer.deallocate()
  let bytes = Array(text.utf8)
  answer = .allocate(capacity: bytes.count)
  _ = answer.initialize(from: bytes)
  return UnsafeMutableRawPointer(answer.baseAddress!)
}

@_expose(wasm, "site_allocate") @_cdecl("site_allocate")
public func allocate(_ count: Int) -> UnsafeMutableRawPointer {
  .allocate(byteCount: count, alignment: 1)
}

@_expose(wasm, "site_answer_length") @_cdecl("site_answer_length")
public func answerLength() -> Int { answer.count }

@_expose(wasm, "site_catalog") @_cdecl("site_catalog")
public func catalog() -> UnsafeMutableRawPointer { reply(Site.catalog()) }

/// `query` は `site_allocate` でもらった場所に書いたもので、ここで返します。
@_expose(wasm, "site_evaluate") @_cdecl("site_evaluate")
public func evaluate(_ query: UnsafeMutableRawPointer, _ count: Int) -> UnsafeMutableRawPointer {
  let text = String(decoding: UnsafeRawBufferPointer(start: query, count: count), as: UTF8.self)
  query.deallocate()
  return reply(Site.evaluate(query: text))
}
