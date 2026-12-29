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

@Suite struct SameTypeTests {

  @Test func subjectFirst() {
    same(
      She().predicate(Buy { Phone().a().old() }).tense(Past()),
      She { Buy { Phone().old().a() } }.tense(Past()),
      "She bought an old phone.")
    same(She().predicate(Sleep()), She { Sleep() }, "She sleeps.")
    same(
      They().predicate(Be { Teacher().plural() }), They { Be { Teacher().plural() } },
      "They are teachers.")
    same(
      She().predicate(
        Give {
          He()
          Book().a()
        }),
      She {
        Give {
          He()
          Book().a()
        }
      }, "She gives him a book.")
    same(
      She().predicate(Listen { To { Music() } }), She { Listen { To { Music() } } }, "She listens to music.")
    same(
      FormalIt().predicate(
        Be {
          Great()
          ToInfinitive { Watch { Movie().plural() } }
        }),
      FormalIt {
        Be {
          Great()
          ToInfinitive { Watch { Movie().plural() } }
        }
      },
      "It is great to watch movies.")
    same(
      Gerund { Buy { Gift().plural() } }.predicate(Be { Stressful() }),
      Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }, "Buying gifts is stressful.")
  }

  @Test func modifiersOfThePredicate() {
    same(
      She().predicate(Buy { Phone().a() }.manner(Quickly())).tense(Past()),
      She { Buy { Phone().a() } }.tense(Past()).manner(Quickly()),
      "She quickly bought a phone.")
    same(
      She().predicate(Come().purpose(See { He() })).tense(Past()),
      She { Come() }.tense(Past()).purpose(See { He() }), "She came to see him.")
    same(
      She().predicate(Eat().at(School()).negative()).tense(Past()),
      She { Eat() }.tense(Past()).negative().at(School()), "She did not eat at school.")
    same(
      She().predicate(Eat().perfect()), She { Eat() }.perfect(), "She has eaten.")
  }

  @Test func auxiliaries() {
    let eat = She().predicate(Eat())
    same(eat.negative().perfect().tense(Past()), eat.tense(Past()).perfect().negative(), "She had not eaten.")
    same(eat.perfect().modal(Can()).negative(), eat.negative().modal(Can()).perfect(), "She cannot have eaten.")
    same(eat.question().tense(Past()).negative(), eat.negative().tense(Past()).question(), "Did she not eat?")
    same(eat.question().modal(Can()), eat.modal(Can()).question(), "Can she eat?")
    same(
      eat.frequency(Always()).tense(Past()).negative(), eat.negative().tense(Past()).frequency(Always()),
      "She did not always eat.")
  }

  @Test func wordsAroundANoun() {
    same(Phone().a().old(), Phone().old().a(), "an old phone")
    same(Phone().the().old().black(), Phone().old().the().black(), "the old black phone")
    same(Phone().the().old().black(), Phone().old().black().the(), "the old black phone")
    same(Phone().old().plural().the(), Phone().plural().the().old(), "the old phones")
    same(Phone().the().on(Table().the()), Phone().on(Table().the()).the(), "the phone on the table")
    same(Phone().on(Table().the()).plural().the(), Phone().plural().the().on(Table().the()), "the phones on the table")
    same(Coffee().the().good(), Coffee().good().the(), "the good coffee")
  }

  @Test func insideRelativeClauses() {
    same(
      Phone().the().old().that { phone in He().predicate(Leave { phone }).tense(Past()) },
      Phone().old().the().that { phone in He { Leave { phone } }.tense(Past()) },
      "the old phone that he left")
    same(
      Man().the().who { man in man.predicate(Leave()).tense(Past()) },
      Man().the().who { man in man { Leave() }.tense(Past()) },
      "the man who left")
    same(
      Table().the().that { table in He().predicate(Leave { It() }.on(table)).tense(Past()) },
      Table().the().that { table in He { Leave { It() } }.tense(Past()).on(table) },
      "the table that he left it on")
    same(
      Woman().the().who { woman in woman.predicate(Buy { Phone().a().old() }).tense(Past()) },
      Woman().the().who { woman in woman { Buy { Phone().old().a() } }.tense(Past()) },
      "the woman who bought an old phone")
  }

  @Test func questionsWithAGap() {
    same(
      What { thing in She().predicate(PickUp { thing }) }.tense(Past()),
      What { thing in She { PickUp { thing } }.tense(Past()) }, "What did she pick up?")
    same(
      Who { person in person.predicate(Leave()) }.tense(Past()), Who { person in person { Leave() }.tense(Past()) },
      "Who left?")
  }

  /// Subject first, then the predicate, with the tense in front of both.
  @Test func theTypeReadsInOrder() {
    #expect(
      String(describing: type(of: She().predicate(Buy { Phone().a().old() }).tense(Past())))
        == "SubjectPredicate<Past<NoTime>, She, VerbFrame<BuyVerb, SVO<DeterminedNoun<ModifiedNoun<Phone, Old>, IndefiniteArticle>>, Subjectless>, Affirmative, SimpleAspect, Complete>"
    )
    #expect(
      String(describing: type(of: Buy { Gift().a() }))
        == "VerbFrame<BuyVerb, SVO<DeterminedNoun<Gift, IndefiniteArticle>>, Subjectless>")
  }
}
