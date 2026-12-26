// MARK: - Things

public struct Phone: ThingNoun {
  public let lexeme = NounLexeme("phone")
  public init() {}
}

public struct Table: ThingNoun {
  public let lexeme = NounLexeme("table")
  public init() {}
}

public struct Book: ThingNoun {
  public let lexeme = NounLexeme("book")
  public init() {}
}

public struct Letter: ThingNoun {
  public let lexeme = NounLexeme("letter")
  public init() {}
}

public struct Email: ThingNoun {
  public let lexeme = NounLexeme("email")
  public init() {}
}

public struct Movie: ThingNoun {
  public let lexeme = NounLexeme("movie")
  public init() {}
}

public struct Apple: ThingNoun {
  public let lexeme = NounLexeme("apple")
  public init() {}
}

public struct Umbrella: ThingNoun {
  public let lexeme = NounLexeme("umbrella")
  public init() {}
}

public struct Box: ThingNoun {
  public let lexeme = NounLexeme("box")
  public init() {}
}

public struct City: ThingNoun {
  public let lexeme = NounLexeme("city")
  public init() {}
}

public struct University: ThingNoun {
  public let lexeme = NounLexeme("university", sound: .consonant)
  public init() {}
}

public struct Room: ThingNoun {
  public let lexeme = NounLexeme("room")
  public init() {}
}

public struct Dog: ThingNoun {
  public let lexeme = NounLexeme("dog")
  public init() {}
}

/// "go to school", but "go to the old school"
public struct School: ActivityPlace {
  public let lexeme = NounLexeme("school")
  public init() {}
}

// MARK: - People

public struct Friend: PersonNoun {
  public let lexeme = NounLexeme("friend")
  public init() {}
}

public struct Teacher: PersonNoun {
  public let lexeme = NounLexeme("teacher")
  public init() {}
}

public struct Student: PersonNoun {
  public let lexeme = NounLexeme("student")
  public init() {}
}

public struct Man: PersonNoun {
  public let lexeme = NounLexeme("man", plural: "men")
  public init() {}
}

public struct Woman: PersonNoun {
  public let lexeme = NounLexeme("woman", plural: "women")
  public init() {}
}

public struct Child: PersonNoun {
  public let lexeme = NounLexeme("child", plural: "children")
  public init() {}
}

// MARK: - Uncountable nouns

public struct Water: MassNoun {
  public let word = Word("water")
  public init() {}
}

public struct Coffee: MassNoun {
  public let word = Word("coffee")
  public init() {}
}

public struct Music: MassNoun {
  public let word = Word("music")
  public init() {}
}

public struct English: MassNoun {
  public let word = Word("English")
  public init() {}
}

// MARK: - Pronouns

public struct I: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("I"),
    objective: Word("me"),
    agreement: Agreement(person: .first, number: .singular)
  )
  public init() {}
}

public struct You: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("you"),
    objective: Word("you"),
    agreement: Agreement(person: .second, number: .singular)
  )
  public init() {}
}

public struct He: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("he"),
    objective: Word("him"),
    agreement: Agreement(person: .third, number: .singular)
  )
  public init() {}
}

public struct She: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("she"),
    objective: Word("her"),
    agreement: Agreement(person: .third, number: .singular)
  )
  public init() {}
}

public struct It: Pronoun {
  public typealias Referent = Nonhuman
  public let lexeme = PronounLexeme(
    subjective: Word("it"),
    objective: Word("it"),
    agreement: Agreement(person: .third, number: .singular)
  )
  public init() {}
}

public struct We: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("we"),
    objective: Word("us"),
    agreement: Agreement(person: .first, number: .plural)
  )
  public init() {}
}

public struct They: Pronoun {
  public typealias Referent = Human
  public let lexeme = PronounLexeme(
    subjective: Word("they"),
    objective: Word("them"),
    agreement: Agreement(person: .third, number: .plural)
  )
  public init() {}
}
