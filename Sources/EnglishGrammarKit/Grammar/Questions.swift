// 疑問文。形は節で、それだけで文になれます。

/// 疑問文の種類。``YesNo`` / ``WhatWord`` / ``WhoWord`` です。
///
/// 用語: このパッケージの名前です。疑問文（question）とその種類です。
///
/// 出典: [Yes–no question, Wikipedia](https://en.wikipedia.org/wiki/Yes%E2%80%93no_question)
public protocol QuestionKind: Sendable {
  static var _mood: _Mood { get }
}

/// Yes / No で答える疑問文: Does she go?
///
/// 用語: yes–no question（Yes / No で答える疑問文）。文法の用語です。
///
/// 出典: [Yes–no question, Wikipedia](https://en.wikipedia.org/wiki/Yes%E2%80%93no_question)
public enum YesNo: QuestionKind { public static let _mood = _Mood.yesNoQuestion }
/// what で尋ねる疑問文: What does she buy?
///
/// 用語: このパッケージの名前です。疑問詞（interrogative word）です。
///
/// 出典: [Interrogative word, Wikipedia](https://en.wikipedia.org/wiki/Interrogative_word)
public enum WhatWord: QuestionKind { public static let _mood = _Mood.question(word: "what") }
/// who で尋ねる疑問文: Who left?
///
/// 用語: このパッケージの名前です。疑問詞（interrogative word）です。
///
/// 出典: [Interrogative word, Wikipedia](https://en.wikipedia.org/wiki/Interrogative_word)
public enum WhoWord: QuestionKind { public static let _mood = _Mood.question(word: "who") }

/// 疑問文であることと、その時制か助動詞。
///
/// 英語の疑問文は、時制を持つ語を主語の前に出します。だから、時制と同じ場所（``Finiteness``）に入ります。
///
/// ```swift
/// She {
///   Go()
/// }
/// .question()
/// .tense(.past)
///
/// // SubjectPredicate<Question<YesNo, Past<NoTime>>, She, …, Asked>   Did she go?
/// ```
///
/// 用語: このパッケージの名前です。疑問文（question）とその種類です。
///
/// 出典: [Yes–no question, Wikipedia](https://en.wikipedia.org/wiki/Yes%E2%80%93no_question)
public struct Question<Kind: QuestionKind, Base: Finiteness>: Finiteness {
  let base: Base

  public func _decide(_ environment: inout _GrammarEnvironment) {
    environment = environment.question(Kind._mood)
    base._decide(&environment)
  }

  public func _finish(_ clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    base._finish(&clause, in: environment)
  }
}

extension Question: DecidedFiniteness where Base: DecidedFiniteness {}

extension VerbHeaded {
  /// 疑問文になった形。
  public typealias Asking<Kind: QuestionKind> =
    SubjectPredicate<Question<Kind, Finiteness>, Subject, Predicate, Polarity, Aspect, Asked>

  fileprivate func asking<Kind: QuestionKind>(_: Kind.Type) -> Asking<Kind> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: Question(base: structure.finiteness), subject: structure.subject, predicate: structure.predicate)
  }
}

extension Clause where Saturation: Statement {
  /// Yes / No で答える疑問文にします。
  ///
  /// 文になれる節だけが対象です。関係代名詞の節の中は、疑問文の語順になりません。
  ///
  /// - 正: `Does she go?` / `Is she busy?`
  /// - 誤: `the phone that did he leave`
  public func question() -> Asking<YesNo> { asking(YesNo.self) }
}

extension VerbHeaded where Saturation: Incomplete {
  @available(*, unavailable, message: "関係代名詞の節や疑問詞の中は、疑問文の語順になりません")
  public func question() -> Self { self }
}

extension VerbHeaded where Saturation == Asked {
  @available(*, unavailable, message: "もう疑問文です。.question() は1回だけです")
  public func question() -> Self { self }
}

/// what で尋ねる疑問文。
///
/// 関係代名詞の節と同じく、尋ねるものが抜けた節を渡します。尋ねているのは「何か」（``Something``）です。
///
/// - 正: What did she pick up?
///
///   ```swift
///   What { thing in
///     She {
///       PickUp {
///         thing
///       }
///     }
///   }
///   .tense(.past)
///   ```
/// - 誤: `What did she pick up it?` → 空いた場所がない
public func What<Content: Clause>(_ content: (Gap<Something>) -> Content) -> Content.Asking<WhatWord>
where Content.Saturation: Incomplete, Content.Saturation.Missing == Something {
  content(Gap()).asking(WhatWord.self)
}

@available(*, unavailable, message: "節に空いた場所がありません。What did she pick up it? のように、二重に書いていませんか")
public func What<Content: Clause>(_ content: (Gap<Something>) -> Content) -> Content
where Content.Saturation: Statement { fatalError() }

/// who で尋ねる疑問文。
///
/// 主語を尋ねるときは、do を使わず語順もそのままです。尋ねているのは「だれか」（``Someone``）です。
///
/// - 正: `Who picked it up?` / `Who did she see?`
/// - 誤: `Who did pick it up?`（強調でなければ did は要らない）
public func Who<Content: Clause>(_ content: (Gap<Someone>) -> Content) -> Content.Asking<WhoWord>
where Content.Saturation: Incomplete, Content.Saturation.Missing == Someone {
  content(Gap()).asking(WhoWord.self)
}

@available(*, unavailable, message: "節に空いた場所がありません。Who did she see him? のように、二重に書いていませんか")
public func Who<Content: Clause>(_ content: (Gap<Someone>) -> Content) -> Content
where Content.Saturation: Statement { fatalError() }
