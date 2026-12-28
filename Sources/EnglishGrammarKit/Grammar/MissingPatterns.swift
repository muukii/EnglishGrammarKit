// 動詞が取らない文型を使ったときの説明。
//
// どの文型を取れるかは、動詞の protocol（VerbClasses.swift）で決まります。
// ここには、その理由を日本語で出すための「使えない書き方」だけを置いています。
// 目的語を取らない動詞の説明は、動詞ごとに CommonMistakes.swift にあります。
//
// Keep this list short. Each overload makes it slower to explain a mistake deep inside a long sentence.

extension Verb {
  @available(*, unavailable, message: "この動詞は、第1文型 SV では使えません。目的語か補語が必要です")
  public func callAsFunction(subject _: some SubjectPosition, _: _NotNested? = nil) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞は、第1文型 SV では使えません。目的語か補語が必要です")
  public func callAsFunction() -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "この動詞は、補語を取る第2文型 SVC では使えません")
  public func callAsFunction(subject _: some SubjectPosition, complement _: some Adjective) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞は、補語を取る第2文型 SVC では使えません")
  public func callAsFunction(complement _: some Adjective, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "この動詞は、名詞の補語を取る第2文型 SVC では使えません")
  public func callAsFunction(subject _: some SubjectPosition, complement _: some NounPhrase) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞は、名詞の補語を取る第2文型 SVC では使えません")
  public func callAsFunction(complement _: some NounPhrase, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "この動詞は、第4文型 SVOO では使えません")
  public func callAsFunction(subject _: some SubjectPosition, indirectObject _: some NounPhrase, directObject _: some NounPhrase) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞は、第4文型 SVOO では使えません")
  public func callAsFunction(indirectObject _: some NounPhrase, directObject _: some NounPhrase) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "この動詞は、第5文型 SVOC では使えません")
  public func callAsFunction(subject _: some SubjectPosition, object _: some NounPhrase, complement _: some Adjective) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞は、第5文型 SVOC では使えません")
  public func callAsFunction(object _: some NounPhrase, complement _: some Adjective) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "この動詞の目的語のあとに、動詞の原形は続けられません。続けられるのは see や make などです")
  public func callAsFunction(subject _: some SubjectPosition, object _: some NounPhrase, complement _: some VerbPhrase) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "この動詞の目的語のあとに、動詞の原形は続けられません。続けられるのは see や make などです")
  public func callAsFunction(object _: some NounPhrase, complement _: some VerbPhrase) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
}
