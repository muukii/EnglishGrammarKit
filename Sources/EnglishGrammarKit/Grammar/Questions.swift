// 疑問文。形は節で、それだけで文になれます。

/// Yes / No で答える疑問文: Does she go?
public struct YesNoQuestion<Content: Clause>: _PrimitiveVerbHeaded, Clause, Sentence where Content.Saturation: Statement {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Question<Content.Saturation>

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.yesNoQuestion))
  }
}

extension Clause where Saturation: Statement {
  /// Yes / No で答える疑問文にします。
  ///
  /// 文になれる節だけが対象です。関係代名詞の節の中は、疑問文の語順になりません。
  ///
  /// - 正: `Does she go?` / `Is she busy?`
  /// - 誤: `the phone that did he leave`
  public func question() -> YesNoQuestion<Self> { YesNoQuestion(content: self) }
}

extension VerbHeaded where Saturation: Incomplete {
  @available(*, unavailable, message: "関係代名詞の節や疑問詞の中は、疑問文の語順になりません")
  public func question() -> Self { self }
}

/// what で尋ねる疑問文。
///
/// 関係代名詞の節と同じく、尋ねるものが抜けた節を渡します。尋ねているのは「何か」（``Something``）です。
///
/// - 正: `What did she pick up?` ← `What { PickUp(subject: She(), object: $0) }`
/// - 誤: `What did she pick up it?` → 空いた場所がない
public struct What<Content: Clause>: _PrimitiveVerbHeaded, Clause, Sentence {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Question<Content.Saturation>

  let content: Content

  public init(_ content: (Gap<Something>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Something {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。What did she pick up it? のように、二重に書いていませんか")
  public init(_ content: (Gap<Something>) -> Content) where Content.Saturation: Statement { fatalError() }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.question(word: "what")))
  }
}

/// who で尋ねる疑問文。
///
/// 主語を尋ねるときは、do を使わず語順もそのままです。尋ねているのは「だれか」（``Someone``）です。
///
/// - 正: `Who picked it up?` / `Who did she see?`
/// - 誤: `Who did pick it up?`（強調でなければ did は要らない）
public struct Who<Content: Clause>: _PrimitiveVerbHeaded, Clause, Sentence {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Question<Content.Saturation>

  let content: Content

  public init(_ content: (Gap<Someone>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Someone {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。Who did she see him? のように、二重に書いていませんか")
  public init(_ content: (Gap<Someone>) -> Content) where Content.Saturation: Statement { fatalError() }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.question(word: "who")))
  }
}
