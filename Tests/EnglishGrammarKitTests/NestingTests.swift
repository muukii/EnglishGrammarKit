import EnglishGrammarKit
import Testing

/// The same sentence in another order has the same type. A difference is a compile error.
private func same<T: Sentence>(
  _ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  #expect(first.render().text == text, sourceLocation: sourceLocation)
  #expect(first.render() == second.render(), sourceLocation: sourceLocation)
}

private func same<T: NounPhrase>(
  _ first: T, _ second: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  for phrase in [first, second] {
    #expect(I { See { phrase } }.render().text == "I see \(text).", sourceLocation: sourceLocation)
  }
}

/// The words of a noun phrase as the object of a sentence.
private func words(_ phrase: some NounPhrase) -> String {
  String(I { See { phrase } }.render().text.dropFirst("I see ".count).dropLast())
}

@Suite struct NestingTests {

  @Test func structure() {
    let nested = She {
      PickUp {
        The {
          Phone().old()
        }
        .that { phone in
          He {
            Leave { phone }
          }
          .tense(Past())
          .on { The { Table() } }
        }
      }
    }
    .tense(Past())
    .manner(Quickly())

    #expect(nested.render().text == "She quickly picked up the old phone that he left on the table.")
  }

  @Test func onePart() {
    #expect(She { Sleep() }.render().text == "She sleeps.")
    #expect(She { Be { Busy() } }.render().text == "She is busy.")
    #expect(She { Be { A { Teacher() } } }.render().text == "She is a teacher.")
    #expect(They { Be { Teacher().plural() } }.render().text == "They are teachers.")
    #expect(They { Be { A { Team() } } }.render().text == "They are a team.")
    #expect(It { Be { On { The { Table() } } } }.render().text == "It is on the table.")
    #expect(She { Look { Happy() } }.render().text == "She looks happy.")
    #expect(She { Like { Music() } }.render().text == "She likes music.")
    #expect(She { Enjoy { Gerund { Buy { Gift().plural() } } } }.render().text == "She enjoys buying gifts.")
    #expect(She { Want { ToInfinitive { Buy { A { Gift() } } } } }.render().text == "She wants to buy a gift.")
    #expect(She { Listen { To { Music() } } }.render().text == "She listens to music.")
    #expect(She { Wait { For { He() } } }.render().text == "She waits for him.")
    #expect(She { Look { At { He() } } }.render().text == "She looks at him.")
    #expect(She { Go() }.to { School() }.render().text == "She goes to school.")
  }

  @Test func twoParts() {
    #expect(
      She {
        Give {
          He()
          A { Gift() }
        }
      }.render().text == "She gives him a gift.")
    #expect(
      She {
        Give {
          It()
          To { He() }
        }
      }.render().text == "She gives it to him.")
    #expect(
      She {
        Make {
          He()
          Happy()
        }
      }.render().text == "She makes him happy.")
    #expect(
      She {
        Call {
          It()
          A { Problem() }
        }
      }.render().text == "She calls it a problem.")
    #expect(
      She {
        Make {
          Gerund { Buy { Gift().plural() } }
          Stressful()
        }
      }.render().text == "She makes buying gifts stressful.")
    #expect(
      She {
        Watch {
          He()
          Open { The { Box() } }
        }
      }.render().text == "She watches him open the box.")
    #expect(
      She {
        Put {
          It()
          On { The { Table() } }
        }
      }.render().text == "She puts it on the table.")
    #expect(
      FormalIt {
        Be {
          Great()
          ToInfinitive { Watch { Movie().plural() } }
        }
      }.render().text == "It is great to watch movies.")
  }

  @Test func determiners() {
    same(The { Phone().old() }, The { Phone() }.old(), "the old phone")
    #expect(words(A { Phone().old() }) == "an old phone")
    same(The { Phone().plural().old() }, The { Phone().old().plural() }, "the old phones")
    #expect(words(My { Phone() }.old()) == "my old phone")
    #expect(words(Their { Reaction() }) == "their reaction")
    #expect(words(Every { Phone() }) == "every phone")
    #expect(words(Many { Phone().plural() }) == "many phones")
    #expect(words(Much { Water() }) == "much water")
    #expect(words(This { Phone() }) == "this phone")
    #expect(words(These { Phone().plural() }) == "these phones")
    same(The { Phone().on { The { Table() } } }, The { Phone() }.on { The { Table() } }, "the phone on the table")
  }

  @Test func gaps() {
    #expect(words(The { Man() }.who { man in man { Leave() }.tense(Past()) }) == "the man who left")
    #expect(
      words(
        The { Man() }.that { man in
          She {
            Make {
              man
              Happy()
            }
          }
        }) == "the man that she makes happy")
    #expect(words(A { Book() }.to { book in Read { book } }) == "a book to read")
    #expect(
      words(
        The { Book() }.that { book in
          She {
            Give {
              He()
              book
            }
          }
        }) == "the book that she gives him")
    #expect(What { thing in She { PickUp { thing } } }.tense(Past()).render().text == "What did she pick up?")
    #expect(What { thing in It { Be { thing } } }.render().text == "What is it?")
    #expect(Who { someone in someone { Leave() } }.tense(Past()).render().text == "Who left?")
  }

  /// A long subject takes its predicate after a dot, because Swift doesn't allow `The { … } { … }`.
  @Test func longSubjects() {
    same(
      The { Phone().old() }.predicate { Be { Great() } }, The { Phone() }.old().predicate { Be { Great() } },
      "The old phone is great.")
    #expect(
      The { Man() }.who { man in man { Leave() } }.predicate { Buy { A { Gift() } } }.tense(Past()).render().text
        == "The man who left bought a gift.")
    #expect(
      Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }.render().text == "Buying gifts is stressful.")
    #expect(She { Eat() }.render().text == "She eats.")
    #expect(
      words(The { Book() }.that { book in The { Teacher() }.predicate { Like { book } } })
        == "the book that the teacher likes")
  }

  @Test func prepositions() {
    #expect(She { Go() }.to { School() }.render().text == "She goes to school.")
    #expect(She { Work() }.at { School() }.render().text == "She works at school.")
    #expect(She { Buy { It() } }.for { He() }.render().text == "She buys it for him.")
    #expect(
      She { Talk() }.about { Gerund { Buy { Gift().plural() } } }.render().text == "She talks about buying gifts.")
    #expect(I { See { The { Man() }.in { The { Room() } } } }.render().text == "I see the man in the room.")
    #expect(I { See { The { Man() } }.in { The { Room() } } }.render().text == "I see the man in the room.")
    same(The { Phone().on { The { Table() } } }, The { Phone() }.on { The { Table() } }, "the phone on the table")
    #expect(
      words(The { Table() }.that { table in He { Leave { It() } }.tense(Past()).on { table } })
        == "the table that he left it on")
    #expect(words(A { Friend() }.to { friend in Go().with { friend } }) == "a friend to go with")
    #expect(What { thing in She { Talk() }.about { thing } }.render().text == "What does she talk about?")
    #expect(
      She { Want { ToInfinitive { Eat().negative().with { He() } } } }.render().text == "She wants not to eat with him."
    )
  }

  /// `Any` around a nested sentence doesn't get in the way of its type.
  @Test func insideOtherCalls() {
    func text(_ values: Any...) -> String { values.map { "\($0)" }.joined() }
    #expect(text(She { Buy { It() } }.render().text) == "She buys it.")
    #expect([She { Buy { It() } }.tense(Past()).render().text] == ["She bought it."])
    #expect(text(type(of: She { Eat() })) == text(type(of: She { Eat() })))
    #expect("\(She { Eat() }.render().text)" == "She eats.")
  }

  /// Every dot that takes a closure, where the surrounding call takes `Any`, as `print` does.
  @Test func dotsInsideOtherCalls() {
    func text(_ values: Any...) -> String { values.map { "\($0)" }.joined() }
    #expect(text(She { Sleep() }.on { The { Table() } }.render().text) == "She sleeps on the table.")
    #expect(
      text(She { Sleep() }.in { The { Room() } }.with { He() }.render().text) == "She sleeps in the room with him.")
    #expect(text(She { Come() }.from { School() }.tense(Past()).render().text) == "She came from school.")
    #expect(text(She { Work() }.at { School() }.render().text) == "She works at school.")
    #expect(text(She { Go() }.to { School() }.render().text) == "She goes to school.")
    #expect(text(She { Buy { It() } }.for { He() }.render().text) == "She buys it for him.")
    #expect(text(She { Talk() }.about { The { Movie() } }.render().text) == "She talks about the movie.")
    #expect(text(She { Eat() }.negative().with { He() }.render().text) == "She does not eat with him.")
    #expect(
      text(The { Phone() }.on { The { Table() } }.predicate { Be { Old() } }.render().text)
        == "The phone on the table is old.")
    #expect(
      text(The { Man() }.who { man in man { Leave() } }.predicate { Eat() }.render().text) == "The man who leaves eats."
    )
    #expect(text(What { thing in She { Talk() }.about { thing } }.render().text) == "What does she talk about?")
    #expect(
      text(I { See { The { Table() }.that { table in He { Leave { It() } }.on { table } } } }.render().text)
        == "I see the table that he leaves it on.")
    #expect(
      text(She { Want { A { Book() }.to { book in Read { book } } } }.render().text) == "She wants a book to read.")
    #expect("\(She { Sleep() }.on { The { Table() } }.render().text)" == "She sleeps on the table.")
    #expect(She { Sleep() }.on { The { Table() } }.render().text == "She sleeps on the table.")
    #expect([She { Go() }.to { School() }.render().text] == ["She goes to school."])
    #expect(
      text(type(of: The { Phone() }.on { The { Table() } })) == text(type(of: The { Phone() }.on { The { Table() } })))
  }

  @Test func modifiers() {
    let eat = She { Eat() }
    same(eat.negative().perfect(), She { Eat().perfect().negative() }, "She has not eaten.")
    same(eat.modal(Can()).question(), She { Eat() }.question().modal(Can()), "Can she eat?")
    same(
      She { Buy { It() }.manner(Quickly()) }.tense(Past()), She { Buy { It() } }.tense(Past()).manner(Quickly()),
      "She quickly bought it.")
  }

  /// The parts of a reusable clause can be nested as well.
  @Test func composition() {
    struct Routine<Person: NounPhrase>: Clause, Sentence {
      let person: Person
      var body: some PlainClause<LikeVerb> {
        person {
          Like { Music() }
        }
      }
    }
    #expect(Routine(person: She()).negative().render().text == "She does not like music.")
    #expect(Routine(person: The { Teacher() }).tense(Past()).render().text == "The teacher liked music.")
  }
}
