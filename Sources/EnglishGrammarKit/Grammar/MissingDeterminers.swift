// 限定詞を忘れたときの説明。
//
// Phone() は名詞で、名詞句ではないので、文に入れるとコンパイルできません。
// ここには、その理由を日本語で出すための「使えない書き方」だけを置いています。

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
