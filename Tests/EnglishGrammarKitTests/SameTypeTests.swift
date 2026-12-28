import EnglishGrammarKit
import Testing

/// The same sentence has the same type, whatever order it is written in.
///
/// Both arguments have to be of one type `T`, so a difference is a compile error.
private func same<T: Sentence>(_ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation) {
  #expect(first.render().text == text, sourceLocation: sourceLocation)
  #expect(second.render().text == text, sourceLocation: sourceLocation)
}

private func same<T: NounPhrase>(_ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation) {
  for phrase in [first, second] {
    #expect(
      Like(subject: I(), object: phrase).render().text == "I like \(text).", sourceLocation: sourceLocation)
  }
}

@Suite struct SameTypeTests {

  @Test func subjectFirst() {
    same(
      She().predicate(Buy(object: Phone().a().old())).tense(Past()),
      Buy(subject: She(), object: Phone().old().a()).tense(Past()),
      "She bought an old phone.")
    same(She().predicate(Sleep()), Sleep(subject: She()), "She sleeps.")
    same(
      They().predicate(Be(complement: Teacher().plural())), Be(subject: They(), complement: Teacher().plural()),
      "They are teachers.")
    same(
      She().predicate(Give(indirectObject: He(), directObject: Book().a())),
      Give(subject: She(), indirectObject: He(), directObject: Book().a()), "She gives him a book.")
    same(
      She().predicate(Listen(to: Music())), Listen(subject: She(), to: Music()), "She listens to music.")
    same(
      FormalIt().predicate(Be(complement: Great(), to: Watch(object: Movie().plural()))),
      Be(subject: FormalIt(), complement: Great(), to: Watch(object: Movie().plural())),
      "It is great to watch movies.")
    same(
      Gerund(Buy(object: Gift().plural())).predicate(Be(complement: Stressful())),
      Be(subject: Gerund(Buy(object: Gift().plural())), complement: Stressful()), "Buying gifts is stressful.")
  }

  @Test func modifiersOfThePredicate() {
    same(
      She().predicate(Buy(object: Phone().a()).manner(Quickly())).tense(Past()),
      Buy(subject: She(), object: Phone().a()).tense(Past()).manner(Quickly()),
      "She quickly bought a phone.")
    same(
      She().predicate(Come().purpose(See(object: He()))).tense(Past()),
      Come(subject: She()).tense(Past()).purpose(See(object: He())), "She came to see him.")
    same(
      She().predicate(Eat().at(School()).negative()).tense(Past()),
      Eat(subject: She()).tense(Past()).negative().at(School()), "She did not eat at school.")
    same(
      She().predicate(Eat().perfect()), Eat(subject: She()).perfect(), "She has eaten.")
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
      Phone().the().old().that { He().predicate(Leave(object: $0)).tense(Past()) },
      Phone().old().the().that { Leave(subject: He(), object: $0).tense(Past()) },
      "the old phone that he left")
    same(
      Man().the().who { $0.predicate(Leave()).tense(Past()) }, Man().the().who { Leave(subject: $0).tense(Past()) },
      "the man who left")
    same(
      Table().the().that { He().predicate(Leave(object: It()).on($0)).tense(Past()) },
      Table().the().that { Leave(subject: He(), object: It()).tense(Past()).on($0) },
      "the table that he left it on")
    same(
      Woman().the().who { $0.predicate(Buy(object: Phone().a().old())).tense(Past()) },
      Woman().the().who { Buy(subject: $0, object: Phone().old().a()).tense(Past()) },
      "the woman who bought an old phone")
  }

  @Test func questionsWithAGap() {
    same(
      What { She().predicate(PickUp(object: $0)) }.tense(Past()),
      What { PickUp(subject: She(), object: $0).tense(Past()) }, "What did she pick up?")
    same(Who { $0.predicate(Leave()) }.tense(Past()), Who { Leave(subject: $0).tense(Past()) }, "Who left?")
  }

  /// Subject first, then the predicate, with the tense in front of both.
  @Test func theTypeReadsInOrder() {
    #expect(
      String(describing: type(of: She().predicate(Buy(object: Phone().a().old())).tense(Past())))
        == "SubjectPredicate<Past<NoTime>, She, VerbFrame<BuyVerb, SVO<DeterminedNoun<ModifiedNoun<Phone, Old>, IndefiniteArticle>>, Subjectless>, Affirmative, SimpleAspect, Complete>"
    )
    #expect(
      String(describing: type(of: Buy(object: Gift().a())))
        == "VerbFrame<BuyVerb, SVO<DeterminedNoun<Gift, IndefiniteArticle>>, Subjectless>")
  }
}
