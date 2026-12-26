/// The first sound of a word. It decides between "a" and "an".
public enum InitialSound: Sendable, Hashable { case vowel, consonant }

/// One written word and how it starts.
public struct Word: Sendable, Hashable {
  let text: String
  let sound: InitialSound

  /// `sound` is guessed from the spelling. Pass it for words like "hour" and "university".
  public init(_ text: String, sound: InitialSound? = nil) {
    self.text = text
    self.sound = sound ?? (Spelling.startsWithVowelLetter(text) ? .vowel : .consonant)
  }
}

public struct NounLexeme: Sendable, Hashable {
  let singular: Word
  let plural: Word

  /// `plural` follows the spelling rules. Pass it for irregular nouns.
  public init(_ singular: String, plural: String? = nil, sound: InitialSound? = nil) {
    self.singular = Word(singular, sound: sound)
    self.plural = Word(plural ?? Spelling.addingS(to: singular), sound: sound)
  }
}

public struct PronounLexeme: Sendable, Hashable {
  let subjective: Word
  let objective: Word
  let agreement: Agreement
}

public struct VerbLexeme: Sendable, Hashable {
  let base: String
  let thirdSingular: String
  let past: String
  /// "up" in "pick up"
  let particle: String?
  let isBe: Bool

  /// Forms follow the spelling rules. Pass `past` for irregular verbs.
  public init(_ base: String, thirdSingular: String? = nil, past: String? = nil, particle: String? = nil) {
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

  static let be = VerbLexeme(be: ())

  /// The form that carries tense and agreement: "goes", "went", "are".
  func finite(_ tense: Tense.Base, _ agreement: Agreement) -> String {
    if isBe {
      switch (tense, agreement.person, agreement.number) {
      case (.present, .first, .singular): return "am"
      case (.present, .third, .singular): return "is"
      case (.present, _, _): return "are"
      case (.past, .first, .singular), (.past, .third, .singular): return "was"
      case (.past, _, _): return "were"
      }
    }
    switch tense {
    case .past: return past
    case .present: return agreement.isThirdSingular ? thirdSingular : base
    }
  }

  static let `do` = VerbLexeme("do", past: "did")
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
