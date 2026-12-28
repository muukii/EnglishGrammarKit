/// 単語の最初の音。a と an は、つづりではなく音で決まります。
///
/// - 正: `an hour`（h を読まない） / `a university`（「ユ」の音で始まる）
/// - 誤: `a hour` / `an university`
public enum InitialSound: Sendable, Hashable { case vowel, consonant }

/// One written word and how it starts.
struct Word: Sendable, Hashable {
  let text: String
  let sound: InitialSound

  init(_ text: String, sound: InitialSound? = nil) {
    self.text = text
    self.sound = sound ?? (Spelling.startsWithVowelLetter(text) ? .vowel : .consonant)
  }
}

/// 動詞の活用。原形、三人称単数現在形、過去形です。
///
/// 規則動詞は原形だけを書きます。不規則な形だけ、足して書きます。
///
/// ```swift
/// VerbForms("work")                                      // works, worked
/// VerbForms("go", past: "went")                          // goes, went
/// VerbForms("stop", past: "stopped")                     // 子音を重ねる動詞
/// VerbForms("have", thirdSingular: "has", past: "had")
/// VerbForms("pick", particle: "up")                      // 句動詞 pick up
/// ```
public struct VerbForms: Sendable, Hashable {
  let base: String
  let thirdSingular: String
  let past: String
  /// "up" in "pick up"
  let particle: String?
  let isBe: Bool

  public init(
    _ base: String,
    thirdSingular: String? = nil,
    past: String? = nil,
    particle: String? = nil
  ) {
    self.base = base
    self.thirdSingular = thirdSingular ?? Spelling.addingS(to: base)
    self.past = past ?? Spelling.addingEd(to: base)
    self.particle = particle
    self.isBe = false
  }

  private init(be: Void) {
    base = "be"
    thirdSingular = "is"
    past = "was"
    particle = nil
    isBe = true
  }

  static let be = VerbForms(be: ())
  static let `do` = VerbForms("do", past: "did")

  /// The form that carries tense and agreement: "goes", "went", "are".
  func finite(_ tense: Tense.Base, _ agreement: Agreement) -> String {
    if isBe {
      return switch (tense, agreement) {
      case (.present, .firstSingular): "am"
      case (.present, .thirdSingular): "is"
      case (.present, .thirdPlural): "are"
      case (.past, .firstSingular), (.past, .thirdSingular): "was"
      case (.past, .thirdPlural): "were"
      }
    }
    return switch (tense, agreement) {
    case (.past, _): past
    case (.present, .thirdSingular): thirdSingular
    case (.present, _): base
    }
  }
}

enum Spelling {
  static func startsWithVowelLetter(_ word: String) -> Bool {
    word.first.map { "aeiou".contains($0.lowercased()) } ?? false
  }

  private static func endsInConsonantY(_ word: String) -> Bool {
    guard word.hasSuffix("y"), let previous = word.dropLast().last else { return false }
    return !"aeiou".contains(previous)
  }

  static func addingS(to word: String) -> String {
    if endsInConsonantY(word) { return word.dropLast() + "ies" }
    if ["s", "x", "z", "ch", "sh", "o"].contains(where: word.hasSuffix) { return word + "es" }
    return word + "s"
  }

  static func addingEd(to word: String) -> String {
    if endsInConsonantY(word) { return word.dropLast() + "ied" }
    return word + (word.hasSuffix("e") ? "d" : "ed")
  }
}
