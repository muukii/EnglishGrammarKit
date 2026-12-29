/// 単語の最初の音。a と an は、つづりではなく音で決まります。
///
/// - 正: `an hour`（h を読まない） / `a university`（「ユ」の音で始まる）
/// - 誤: `a hour` / `an university`
public enum InitialSound: Sendable, Hashable { case vowel, consonant }

/// 1つの単語のつづりと、最初の音。
///
/// ```swift
/// Spelling("advice")
/// Spelling("honesty", sound: .vowel)   // つづりと違う音で始まる
/// ```
public struct Spelling: Sendable, Hashable {
  let text: String
  let sound: InitialSound

  public init(_ text: String, sound: InitialSound? = nil) {
    self.text = text
    self.sound = sound ?? (SpellingRules.startsWithVowelLetter(text) ? .vowel : .consonant)
  }
}

/// 可算名詞の単数形と複数形。
public struct CountableForms: Sendable, Hashable {
  let singular: Spelling
  let plural: Spelling

  /// - Parameters:
  ///   - singular: 単数形。
  ///   - plural: 不規則な複数形。省くと、つづりの規則で作ります。
  ///   - sound: 最初の音。a と an を分けます。省くと、つづりから決めます。
  public init(_ singular: String, plural: String? = nil, sound: InitialSound? = nil) {
    self.singular = Spelling(singular, sound: sound)
    self.plural = Spelling(plural ?? SpellingRules.addingS(to: singular), sound: sound)
  }
}

/// 人称代名詞の主格と目的格、一緒に使う動詞の形。人称代名詞は増えないので、自分では作れません。
public struct PronounForms: Sendable, Hashable {
  let subjective: Spelling
  let objective: Spelling
  let agreement: Agreement

  init(_ subjective: String, _ objective: String, _ agreement: Agreement) {
    self.subjective = Spelling(subjective)
    self.objective = Spelling(objective)
    self.agreement = agreement
  }
}

/// 形容詞のつづりと、並べるときの種類。
public struct AdjectiveForm: Sendable, Hashable {
  let word: Spelling
  let category: AdjectiveCategory

  public init(_ text: String, _ category: AdjectiveCategory, sound: InitialSound? = nil) {
    word = Spelling(text, sound: sound)
    self.category = category
  }
}

/// 動詞の活用。原形、三人称単数現在形、過去形、過去分詞、ing形です。
///
/// 規則動詞は原形だけを書きます。不規則な形だけ、足して書きます。
///
/// ```swift
/// VerbForms("work")                                      // works, worked
/// VerbForms("buy", past: "bought")                       // 過去分詞も bought
/// VerbForms("go", past: "went", pastParticiple: "gone")  // 過去形と過去分詞が違う動詞
/// VerbForms("stop", past: "stopped", ing: "stopping")    // 子音を重ねる動詞
/// VerbForms("have", thirdSingular: "has", past: "had")
/// VerbForms("pick", particle: "up")                      // 句動詞 pick up
/// ```
public struct VerbForms: Sendable, Hashable {
  let base: String
  let thirdSingular: String
  let past: String
  let pastParticiple: String
  let ing: String
  /// "up" in "pick up"
  let particle: String?
  let isBe: Bool

  public init(
    _ base: String,
    thirdSingular: String? = nil,
    past: String? = nil,
    pastParticiple: String? = nil,
    ing: String? = nil,
    particle: String? = nil
  ) {
    self.base = base
    self.thirdSingular = thirdSingular ?? SpellingRules.addingS(to: base)
    self.past = past ?? SpellingRules.addingEd(to: base)
    self.pastParticiple = pastParticiple ?? self.past
    self.ing = ing ?? SpellingRules.addingIng(to: base)
    self.particle = particle
    self.isBe = false
  }

  private init(be: Void) {
    base = "be"
    thirdSingular = "is"
    past = "was"
    pastParticiple = "been"
    ing = "being"
    particle = nil
    isBe = true
  }

  /// The verb that is left out in "he can".
  static let omitted = VerbForms("")
  var isOmitted: Bool { base.isEmpty }

  static let be = VerbForms(be: ())
  static let `do` = VerbForms("do", past: "did", pastParticiple: "done")
  static let have = VerbForms("have", thirdSingular: "has", past: "had")

  /// The form that carries tense and agreement: "goes", "went", "are".
  func finite(_ tense: _Tense, _ agreement: Agreement) -> String {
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

enum SpellingRules {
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

  static func addingIng(to word: String) -> String {
    if word.hasSuffix("ie") { return word.dropLast(2) + "ying" }
    // "making", but "seeing" and "being"
    let dropsE = word.count > 2 && word.hasSuffix("e") && !["ee", "oe", "ye"].contains(where: word.hasSuffix)
    return (dropsE ? String(word.dropLast()) : word) + "ing"
  }
}
