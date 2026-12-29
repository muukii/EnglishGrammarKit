// 限定詞を忘れたときの説明。
//
// Phone() は名詞で、名詞句ではないので、文に入れるとコンパイルできません。
// ここには、その理由を日本語で出すための「使えない書き方」だけを置いています。

extension PrepositionalPhrase where Object == It {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public init<N: _BareSingular>(_ object: () -> N) { fatalError() }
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
