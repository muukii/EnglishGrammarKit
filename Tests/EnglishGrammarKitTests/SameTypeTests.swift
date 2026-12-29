import EnglishGrammarKit
import Testing

/// The same sentence has the same type, whatever order it is written in.
///
/// Both arguments have to be of one type `T`, so a difference is a compile error.
private func same<T: Sentence>(
  _ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  #expect(first.render().text == text, sourceLocation: sourceLocation)
  #expect(second.render().text == text, sourceLocation: sourceLocation)
}

private func same<T: NounPhrase>(
  _ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  for phrase in [first, second] {
    #expect(
      I { Like { phrase } }.render().text == "I like \(text).", sourceLocation: sourceLocation)
  }
}

/// The words of a noun phrase as the object of a sentence.
private func words(_ phrase: some NounPhrase) -> String {
  String(I { See { phrase } }.render().text.dropFirst("I see ".count).dropLast())
}

@Suite struct SameTypeTests {

  @Test func subjectFirst() {
    same(
      She { Buy { A { Phone() }.old() } }.tense(Past()),
      She { Buy { A { Phone().old() } } }.tense(Past()),
      "She bought an old phone.")
    #expect(She { Sleep() }.render().text == "She sleeps.")
    #expect(They { Be { Teacher().plural() } }.render().text == "They are teachers.")
    #expect(
      She {
        Give {
          He()
          A { Book() }
        }
      }.render().text == "She gives him a book.")
    #expect(She { Listen { To { Music() } } }.render().text == "She listens to music.")
    #expect(
      FormalIt {
        Be {
          Great()
          ToInfinitive { Watch { Movie().plural() } }
        }
      }.render().text == "It is great to watch movies.")
    #expect(
      Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }.render().text == "Buying gifts is stressful.")
  }

  @Test func modifiersOfThePredicate() {
    same(
      She { Buy { A { Phone() } }.manner(Quickly()) }.tense(Past()),
      She { Buy { A { Phone() } } }.tense(Past()).manner(Quickly()),
      "She quickly bought a phone.")
    same(
      She { Come().purpose { See { He() } } }.tense(Past()),
      She { Come() }.tense(Past()).purpose { See { He() } }, "She came to see him.")
    same(
      She { Eat().at { School() }.negative() }.tense(Past()),
      She { Eat() }.tense(Past()).negative().at { School() }, "She did not eat at school.")
    same(
      She { Eat().perfect() }, She { Eat() }.perfect(), "She has eaten.")
  }

  @Test func auxiliaries() {
    let eat = She { Eat() }
    same(eat.negative().perfect().tense(Past()), eat.tense(Past()).perfect().negative(), "She had not eaten.")
    same(eat.perfect().modal(Can()).negative(), eat.negative().modal(Can()).perfect(), "She cannot have eaten.")
    same(eat.question().tense(Past()).negative(), eat.negative().tense(Past()).question(), "Did she not eat?")
    same(eat.question().modal(Can()), eat.modal(Can()).question(), "Can she eat?")
    same(
      eat.frequency(Always()).tense(Past()).negative(), eat.negative().tense(Past()).frequency(Always()),
      "She did not always eat.")
  }

  @Test func wordsAroundANoun() {
    same(A { Phone() }.old(), A { Phone().old() }, "an old phone")
    same(The { Phone() }.old().black(), The { Phone().old() }.black(), "the old black phone")
    same(The { Phone() }.old().black(), The { Phone().old().black() }, "the old black phone")
    same(The { Phone().old().plural() }, The { Phone().plural() }.old(), "the old phones")
    same(The { Phone() }.on { The { Table() } }, The { Phone().on { The { Table() } } }, "the phone on the table")
    same(
      The { Phone().on { The { Table() } }.plural() }, The { Phone().plural() }.on { The { Table() } },
      "the phones on the table")
    same(The { Coffee() }.good(), The { Coffee().good() }, "the good coffee")
  }

  @Test func insideRelativeClauses() {
    same(
      The { Phone() }.old().that { phone in He { Leave { phone } }.tense(Past()) },
      The { Phone().old() }.that { phone in He { Leave { phone } }.tense(Past()) },
      "the old phone that he left")
    #expect(words(The { Man() }.who { man in man { Leave() }.tense(Past()) }) == "the man who left")
    same(
      The { Table() }.that { table in He { Leave { It() }.on { table } }.tense(Past()) },
      The { Table() }.that { table in He { Leave { It() } }.tense(Past()).on { table } },
      "the table that he left it on")
    same(
      The { Woman() }.who { woman in woman { Buy { A { Phone() }.old() } }.tense(Past()) },
      The { Woman() }.who { woman in woman { Buy { A { Phone().old() } } }.tense(Past()) },
      "the woman who bought an old phone")
  }

  @Test func questionsWithAGap() {
    same(
      What { thing in She { PickUp { thing } } }.tense(Past()),
      What { thing in She { PickUp { thing } }.tense(Past()) }, "What did she pick up?")
    same(
      Who { person in person { Leave() } }.tense(Past()), Who { person in person { Leave() }.tense(Past()) },
      "Who left?")
  }

  /// Subject first, then the predicate, with the tense in front of both.
  @Test func theTypeReadsInOrder() {
    #expect(
      String(describing: type(of: She { Buy { A { Phone() }.old() } }.tense(Past())))
        == "SubjectPredicate<Past<NoTime>, She, VerbFrame<BuyVerb, SVO<DeterminedNoun<ModifiedNoun<Phone, Old>, IndefiniteArticle>>, Subjectless>, Affirmative, SimpleAspect, Complete>"
    )
    #expect(
      String(describing: type(of: Buy { A { Gift() } }))
        == "VerbFrame<BuyVerb, SVO<DeterminedNoun<Gift, IndefiniteArticle>>, Subjectless>")
  }
}
