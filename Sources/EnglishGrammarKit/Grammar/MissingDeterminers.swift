// 限定詞を忘れたときの説明。
//
// Phone() は名詞で、名詞句ではないので、文に入れるとコンパイルできません。
// ここには、その理由を日本語で出すための「使えない書き方」だけを置いています。

public typealias _Broken<V: Verb> = VerbClause<FormalIt, V, SV, Subjectless, Complete>

extension Verb {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, _: _NotNested? = nil) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, complement _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, complement _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(complement _: some _BareSingular, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, object _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some _BareSingular, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, indirectObject _: some Sendable, directObject _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, indirectObject _: some _BareSingular, directObject _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, indirectObject _: some Constituent, directObject _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(indirectObject _: some _BareSingular, directObject _: some Sendable) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(indirectObject _: some Constituent, directObject _: some _BareSingular) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, object _: some Sendable, to _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some _BareSingular, to _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some Constituent, to _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some _BareSingular, to _: some Sendable) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some Constituent, to _: some _BareSingular) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, object _: some Sendable, complement _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some _BareSingular, complement _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some Constituent, complement _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some _BareSingular, complement _: some Sendable) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some Constituent, complement _: some _BareSingular) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, to _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, to _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(to _: some _BareSingular, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, for _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, for _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(for _: some _BareSingular, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, at _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, at _: some _BareSingular) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(at _: some _BareSingular, _: _NotNested? = nil) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some _BareSingular, object _: some Sendable, place _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(subject _: some Constituent, object _: some _BareSingular, place _: some Sendable) -> _Broken<Self> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some _BareSingular, place _: some Sendable) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
}

extension VerbHeaded {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func on(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func `in`(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func at(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func from(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func with(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func `for`(_: some _BareSingular) -> Self { self }
}

extension VerbHeaded where Head: TakesTo {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func to(_: some _BareSingular) -> Self { self }
}

extension VerbHeaded where Head: TakesAbout {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func about(_: some _BareSingular) -> Self { self }
}

extension NounHeaded where Form: TakesPrepositionalPhrase {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func on(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func `in`(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func at(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func from(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func with(_: some _BareSingular) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func about(_: some _BareSingular) -> Self { self }
}

extension PrepositionalPhrase where Object == It {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init<N: _BareSingular>(_ object: () -> N) { fatalError() }
  @available(*, unavailable, message: "前置詞の後ろが空くときは、.on { table } のようにドットで続けるか、Listen(to: music) のように引数で書きます")
  public init<A: Antecedent>(_ gap: () -> Gap<A>) { fatalError() }
}

extension PrepositionalPhrase where Object: _BareSingular {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(_ object: Object) { fatalError() }
}

extension _BareSingular {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func that<C: VerbHeaded>(_ clause: (Gap<Self>) -> C) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func that<C: VerbHeaded>(_: OmittedPronoun, _ clause: (Gap<Self>) -> C) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func who<C: VerbHeaded>(_ clause: (Gap<Self>) -> C) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func which<C: VerbHeaded>(_ clause: (Gap<Self>) -> C) -> Self { self }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func to<C: VerbHeaded>(_ clause: (Gap<Self>) -> C) -> Self { self }
}
