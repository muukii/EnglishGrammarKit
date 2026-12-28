/// 様子を表す副詞。動詞の前にも、文の終わりにも置けます: quickly, carefully
///
/// - 正: `She quickly picked up the phone.` / `She picked up the phone quickly.`
/// - 誤: `She picked up quickly the phone.` → 動詞と目的語の間には入らない
public struct MannerAdverb: Sendable, Hashable {
  /// 副詞を置く場所。
  public enum Position: Sendable, Hashable { case beforeVerb, end }

  let text: String
  public init(_ text: String) { self.text = text }
}

/// 動詞と目的語の後ろにだけ置ける、様子を表す副詞: hard, well
///
/// - 正: `She worked hard.`
/// - 誤: `She hard worked.`
public struct FinalMannerAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 頻度を表す副詞。一般動詞の前、be や助動詞の後ろに入ります: always, often
///
/// - 正: `She always goes.` / `She is always busy.`
/// - 誤: `She goes always.` / `She always is busy.`
public struct FrequencyAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 「〜も」のように、文のどこかに焦点を当てる副詞: also
///
/// 頻度の副詞と同じく、一般動詞の前、be や助動詞の後ろに入ります。
///
/// - 正: `She also likes music.` / `It can also be great.`
/// - 誤: `She likes also music.`
public struct FocusAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 場所を表す副詞。前置詞は要りません: here, there
///
/// - 正: `She worked here.`
/// - 誤: `She worked at here.`
public struct PlaceAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 行き先を表す副詞。移動や到着の動詞に付き、to は要りません: home
///
/// - 正: `She went home.` / `She arrived home.`
/// - 誤: `She went to home.` / `She studied home.`
public struct DirectionAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

extension Clause {
  /// 様子を表す副詞を付けます。`at` で場所を選べます。
  public func manner(
    _ adverb: MannerAdverb,
    at position: MannerAdverb.Position = .beforeVerb
  ) -> some Clause<Head, Saturation> {
    adjunct(position == .beforeVerb ? .mannerBeforeVerb(adverb.text) : .mannerAtEnd(adverb.text))
  }

  /// hard や well を付けます。動詞と目的語の後ろに入ります。
  public func manner(_ adverb: FinalMannerAdverb) -> some Clause<Head, Saturation> {
    adjunct(.mannerAfterObject(adverb.text))
  }

  /// 頻度を表す副詞を付けます。
  public func frequency(_ adverb: FrequencyAdverb) -> some Clause<Head, Saturation> {
    adjunct(.frequency(adverb.text))
  }

  /// 焦点を当てる副詞を付けます: also
  public func focus(_ adverb: FocusAdverb) -> some Clause<Head, Saturation> {
    adjunct(.focus(adverb.text))
  }

  /// 場所を表す副詞を付けます。
  public func place(_ adverb: PlaceAdverb) -> some Clause<Head, Saturation> {
    adjunct(.place(adverb.text))
  }
}

extension Clause where Head: TakesDirectionAdverb {
  /// 行き先を表す副詞を付けます: went home
  public func place(_ adverb: DirectionAdverb) -> some Clause<Head, Saturation> {
    adjunct(.place(adverb.text))
  }
}
