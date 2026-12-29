// 重文。文と文を、対等につなぎます。

/// What can come before a conjunction: one clause, or clauses that are already joined.
public protocol _SentencePart: Sendable {
  func _resolveParts(in environment: _GrammarEnvironment) -> _ResolvedParts
}

/// 等位接続詞: and, but, or, so
///
/// - 正: `She is busy, but he can come.`
///
/// 用語: coordinating conjunction（等位接続詞）。文法の用語です。
///
/// 出典: [Conjunction (grammar), Wikipedia](https://en.wikipedia.org/wiki/Conjunction_(grammar))
public protocol Conjunction: Word {
  static var _word: String { get }
}

/// 重文。2つ以上の文を、and や but で対等につないだ文です。
///
/// 時制や否定は、それぞれの文に付けます。つないだあとの全体には付けられません。
///
/// - 正: `She is busy, but he is not busy.`
/// - 誤: `Buying gifts, but he is busy.` → 前が文になっていない
///
/// 用語: compound sentence（重文）。文法の用語です。
///
/// 出典: [Sentence clause structure, Wikipedia](https://en.wikipedia.org/wiki/Sentence_clause_structure)
public struct CompoundSentence<First: _SentencePart, C: Conjunction, Second: Clause>: Sentence, _SentencePart
where Second.Saturation: Independent {
  let first: First
  let second: Second

  public func _resolveParts(in environment: _GrammarEnvironment) -> _ResolvedParts {
    var parts = first._resolveParts(in: environment)
    parts.others.append((C._word, second._resolve(in: environment)))
    return parts
  }

  /// 英文と木を作ります。木の中心は、1つめの文の動詞です。
  public func render() -> Rendering { Linearizer.render(_resolveParts(in: _GrammarEnvironment())) }
}

// つなぐ文の前は平叙文です。最後の文だけは、疑問文にもできます。
extension Clause where Saturation: Statement {
  /// 〜、そして…
  public func and<C: Clause>(_ clause: () -> C) -> CompoundSentence<Self, And, C> where C.Saturation: Independent {
    CompoundSentence(first: self, second: clause())
  }
  /// 〜、しかし…
  public func but<C: Clause>(_ clause: () -> C) -> CompoundSentence<Self, But, C> where C.Saturation: Independent {
    CompoundSentence(first: self, second: clause())
  }
  /// 〜、または…
  public func or<C: Clause>(_ clause: () -> C) -> CompoundSentence<Self, Or, C> where C.Saturation: Independent {
    CompoundSentence(first: self, second: clause())
  }
  /// 〜、だから…
  public func so<C: Clause>(_ clause: () -> C) -> CompoundSentence<Self, So, C> where C.Saturation: Independent {
    CompoundSentence(first: self, second: clause())
  }
}

extension CompoundSentence where Second.Saturation: Statement {
  public func and<N: Clause>(_ clause: () -> N) -> CompoundSentence<Self, And, N> where N.Saturation: Independent {
    CompoundSentence<Self, And, N>(first: self, second: clause())
  }
  public func but<N: Clause>(_ clause: () -> N) -> CompoundSentence<Self, But, N> where N.Saturation: Independent {
    CompoundSentence<Self, But, N>(first: self, second: clause())
  }
  public func or<N: Clause>(_ clause: () -> N) -> CompoundSentence<Self, Or, N> where N.Saturation: Independent {
    CompoundSentence<Self, Or, N>(first: self, second: clause())
  }
  public func so<N: Clause>(_ clause: () -> N) -> CompoundSentence<Self, So, N> where N.Saturation: Independent {
    CompoundSentence<Self, So, N>(first: self, second: clause())
  }
}

extension VerbHeaded where Saturation == Subjectless {
  @available(*, unavailable, message: "but や and でつなぐのは、主語のある文どうしです")
  public func and<C: Clause>(_ clause: () -> C) -> Self { self }
  @available(*, unavailable, message: "but や and でつなぐのは、主語のある文どうしです")
  public func but<C: Clause>(_ clause: () -> C) -> Self { self }
}

extension VerbHeaded where Saturation == Asked {
  @available(*, unavailable, message: "疑問文の後ろに文はつなげません。疑問文は最後に置きます")
  public func and<C: Clause>(_ clause: () -> C) -> Self { self }
  @available(*, unavailable, message: "疑問文の後ろに文はつなげません。疑問文は最後に置きます")
  public func but<C: Clause>(_ clause: () -> C) -> Self { self }
}
