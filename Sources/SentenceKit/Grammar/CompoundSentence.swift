// 重文。文と文を、対等につなぎます。

/// 等位接続詞。学校文法では、and / but / or / so などです。
enum Conjunction: String, Sendable {
  case and, but, or, so
}

/// 重文。2つ以上の文を、and や but で対等につないだ文です。
///
/// 時制や否定は、それぞれの文に付けます。つないだあとの全体には付けられません。
///
/// - 正: `She is busy, but he is not busy.`
/// - 誤: `Buying gifts, but he is busy.` → 前が文になっていない
public struct CompoundSentence: Sendable {
  let first: any Clause
  var others: [(conjunction: Conjunction, clause: any Clause)]

  /// 英文と木を作ります。木の中心は、1つめの文の動詞です。
  public func render() -> Rendering {
    let environment = _GrammarEnvironment()
    return Linearizer.render(
      first._resolve(in: environment),
      others.map { ($0.conjunction, $0.clause._resolve(in: environment)) }
    )
  }

  func adding(_ conjunction: Conjunction, _ clause: any Clause) -> Self {
    var copy = self
    copy.others.append((conjunction, clause))
    return copy
  }
}

// つなぐ文の前は平叙文、後ろは平叙文か疑問文です。
extension Clause where Saturation: Statement {
  /// 〜、そして…
  public func and<C: Clause>(_ clause: C) -> CompoundSentence where C.Saturation: Sentence {
    CompoundSentence(first: self, others: [(.and, clause)])
  }
  /// 〜、しかし…
  public func but<C: Clause>(_ clause: C) -> CompoundSentence where C.Saturation: Sentence {
    CompoundSentence(first: self, others: [(.but, clause)])
  }
  /// 〜、または…
  public func or<C: Clause>(_ clause: C) -> CompoundSentence where C.Saturation: Sentence {
    CompoundSentence(first: self, others: [(.or, clause)])
  }
  /// 〜、だから…
  public func so<C: Clause>(_ clause: C) -> CompoundSentence where C.Saturation: Sentence {
    CompoundSentence(first: self, others: [(.so, clause)])
  }
}

extension CompoundSentence {
  public func and<C: Clause>(_ clause: C) -> Self where C.Saturation: Statement { adding(.and, clause) }
  public func but<C: Clause>(_ clause: C) -> Self where C.Saturation: Statement { adding(.but, clause) }
  public func or<C: Clause>(_ clause: C) -> Self where C.Saturation: Statement { adding(.or, clause) }
  public func so<C: Clause>(_ clause: C) -> Self where C.Saturation: Statement { adding(.so, clause) }
}

extension Clause where Saturation == Subjectless {
  @available(*, unavailable, message: "but や and でつなぐのは、主語のある文どうしです")
  public func and<C: Clause>(_ clause: C) -> CompoundSentence { fatalError() }
  @available(*, unavailable, message: "but や and でつなぐのは、主語のある文どうしです")
  public func but<C: Clause>(_ clause: C) -> CompoundSentence { fatalError() }
}
