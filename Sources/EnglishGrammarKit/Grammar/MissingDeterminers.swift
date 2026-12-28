// 限定詞を忘れたときの説明。
//
// Phone() は名詞で、名詞句ではないので、文に入れるとコンパイルできません。
// ここには、その理由を日本語で出すための「使えない書き方」だけを置いています。

extension VerbFrame {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, complement _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, complement _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(complement _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, object _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, indirectObject _: some Sendable, directObject _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, indirectObject _: some _BareSingular, directObject _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, indirectObject _: some Constituent, directObject _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(indirectObject _: some _BareSingular, directObject _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(indirectObject _: some Constituent, directObject _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, object _: some Sendable, to _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some _BareSingular, to _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some Constituent, to _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some _BareSingular, to _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some Constituent, to _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, object _: some Sendable, complement _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some _BareSingular, complement _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some Constituent, complement _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some _BareSingular, complement _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some Constituent, complement _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, to _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, to _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(to _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, for _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, for _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(for _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, at _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, at _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(at _: some _BareSingular) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some _BareSingular, object _: some Sendable, place _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(subject _: some Constituent, object _: some _BareSingular, place _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Complete { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init(object _: some _BareSingular, place _: some Sendable) where Pattern == SV<Unspoken>, Saturation == Subjectless { fatalError() }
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

extension NounHeaded where Form: DescribableForm {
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
