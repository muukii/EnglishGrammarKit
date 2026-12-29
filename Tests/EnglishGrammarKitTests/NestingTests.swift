import EnglishGrammarKit
import Testing

/// Closures and dots give the same type. A difference is a compile error.
private func same<T: Sentence>(
  _ closure: T, _ dot: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  #expect(closure.render().text == text, sourceLocation: sourceLocation)
  #expect(closure.render() == dot.render(), sourceLocation: sourceLocation)
}

private func same<T: NounPhrase>(
  _ closure: T, _ dot: T, _ text: String, sourceLocation: SourceLocation = #_sourceLocation
) {
  for phrase in [closure, dot] {
    #expect(I { See { phrase } }.render().text == "I see \(text).", sourceLocation: sourceLocation)
  }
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
          .on(The { Table() })
        }
      }
    }
    .tense(Past())
    .manner(Quickly())

    same(
      nested,
      She {
        PickUp {
          Phone().the().old().that { phone in
            He { Leave { phone } }.tense(Past()).on(Table().the())
          }
        }
      }.tense(Past()).manner(Quickly()),
      "She quickly picked up the old phone that he left on the table.")
  }

  @Test func onePart() {
    #expect(She { Sleep() }.render().text == "She sleeps.")
    #expect(She { Be { Busy() } }.render().text == "She is busy.")
    same(She { Be { A { Teacher() } } }, She { Be { Teacher().a() } }, "She is a teacher.")
    #expect(They { Be { Teacher().plural() } }.render().text == "They are teachers.")
    same(They { Be { A { Team() } } }, They { Be { Team().a() } }, "They are a team.")
    same(It { Be { On { The { Table() } } } }, It { Be { On(Table().the()) } }, "It is on the table.")
    #expect(She { Look { Happy() } }.render().text == "She looks happy.")
    #expect(She { Like { Music() } }.render().text == "She likes music.")
    #expect(She { Enjoy { Gerund { Buy { Gift().plural() } } } }.render().text == "She enjoys buying gifts.")
    same(
      She { Want { ToInfinitive { Buy { A { Gift() } } } } },
      She { Want { ToInfinitive { Buy { Gift().a() } } } }, "She wants to buy a gift.")
    #expect(She { Listen { To { Music() } } }.render().text == "She listens to music.")
    #expect(She { Wait { For { He() } } }.render().text == "She waits for him.")
    #expect(She { Look { At { He() } } }.render().text == "She looks at him.")
    #expect(She { Go() }.to(School()).render().text == "She goes to school.")
  }

  @Test func twoParts() {
    same(
      She {
        Give {
          He()
          A { Gift() }
        }
      },
      She {
        Give {
          He()
          Gift().a()
        }
      }, "She gives him a gift.")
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
    same(
      She {
        Call {
          It()
          A { Problem() }
        }
      },
      She {
        Call {
          It()
          Problem().a()
        }
      }, "She calls it a problem.")
    #expect(
      She {
        Make {
          Gerund { Buy { Gift().plural() } }
          Stressful()
        }
      }.render().text == "She makes buying gifts stressful.")
    same(
      She {
        Watch {
          He()
          Open { The { Box() } }
        }
      },
      She {
        Watch {
          He()
          Open { Box().the() }
        }
      }, "She watches him open the box.")
    same(
      She {
        Put {
          It()
          On { The { Table() } }
        }
      },
      She {
        Put {
          It()
          On(Table().the())
        }
      }, "She puts it on the table.")
    #expect(
      FormalIt {
        Be {
          Great()
          ToInfinitive { Watch { Movie().plural() } }
        }
      }.render().text == "It is great to watch movies.")
  }

  @Test func determiners() {
    same(The { Phone().old() }, Phone().the().old(), "the old phone")
    same(A { Phone().old() }, Phone().old().a(), "an old phone")
    same(The { Phone().plural().old() }, Phone().old().plural().the(), "the old phones")
    same(My { Phone() }.old(), Phone().my().old(), "my old phone")
    same(Their { Reaction() }, Reaction().their(), "their reaction")
    same(Every { Phone() }, Phone().every(), "every phone")
    same(Many { Phone().plural() }, Phone().plural().many(), "many phones")
    same(Much { Water() }, Water().much(), "much water")
    same(This { Phone() }, Phone().this(), "this phone")
    same(These { Phone().plural() }, Phone().plural().these(), "these phones")
    same(The { Phone().on(The { Table() }) }, Phone().the().on(Table().the()), "the phone on the table")
  }

  @Test func gaps() {
    same(
      The { Man() }.who { man in man { Leave() }.tense(Past()) },
      Man().the().who { man in man { Leave() }.tense(Past()) }, "the man who left")
    same(
      The { Man() }.that { man in
        She {
          Make {
            man
            Happy()
          }
        }
      },
      Man().the().that { man in
        She {
          Make {
            man
            Happy()
          }
        }
      }, "the man that she makes happy")
    same(
      A { Book() }.to { book in Read { book } }, Book().a().to { book in Read { book } }, "a book to read")
    same(
      The { Book() }.that { book in
        She {
          Give {
            He()
            book
          }
        }
      },
      Book().the().that { book in
        She {
          Give {
            He()
            book
          }
        }
      },
      "the book that she gives him")
    #expect(What { thing in She { PickUp { thing } } }.tense(Past()).render().text == "What did she pick up?")
    #expect(What { thing in It { Be { thing } } }.render().text == "What is it?")
    same(
      Who { someone in someone { Leave() } }.tense(Past()), Who { person in person { Leave() } }.tense(Past()),
      "Who left?")
  }

  /// A long subject takes its predicate after a dot, because Swift doesn't allow `The { … } { … }`.
  @Test func longSubjects() {
    same(
      The { Phone().old() }.predicate { Be { Great() } }, Phone().the().old().predicate { Be { Great() } },
      "The old phone is great.")
    same(
      The { Man() }.who { man in man { Leave() } }.predicate { Buy { A { Gift() } } }.tense(Past()),
      Man().the().who { man in man.predicate(Leave()) }.predicate { Buy { Gift().a() } }.tense(Past()),
      "The man who left bought a gift.")
    #expect(
      Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }.render().text == "Buying gifts is stressful.")
    same(She().predicate { Eat() }, She { Eat() }, "She eats.")
    same(
      The { Book() }.that { book in The { Teacher() }.predicate { Like { book } } },
      Book().the().that { book in Teacher().the().predicate { Like { book } } }, "the book that the teacher likes")
  }

  @Test func prepositions() {
    same(She { Go() }.to { School() }, She { Go() }.to(School()), "She goes to school.")
    same(She { Work() }.at { School() }, She { Work() }.at(School()), "She works at school.")
    same(She { Buy { It() } }.for { He() }, She { Buy { It() } }.for(He()), "She buys it for him.")
    same(
      She { Talk() }.about { Gerund { Buy { Gift().plural() } } },
      She { Talk() }.about(Gerund { Buy { Gift().plural() } }),
      "She talks about buying gifts.")
    same(
      I { See { The { Man() }.in { The { Room() } } } }, I { See { Man().the().in(Room().the()) } },
      "I see the man in the room.")
    same(
      I { See { The { Man() } }.in { The { Room() } } }, I { See { Man().the() } }.in(Room().the()),
      "I see the man in the room.")
    same(Phone().on { The { Table() } }.the(), Phone().the().on(Table().the()), "the phone on the table")
    same(
      The { Table() }.that { table in He { Leave { It() } }.tense(Past()).on { table } },
      Table().the().that { table in He { Leave { It() } }.tense(Past()).on(table) }, "the table that he left it on")
    same(
      A { Friend() }.to { friend in Go().with { friend } }, Friend().a().to { Go().with($0) }, "a friend to go with")
    same(
      What { thing in She { Talk() }.about { thing } }, What { thing in She { Talk() }.about(thing) },
      "What does she talk about?")
    same(
      She { Want { ToInfinitive { Eat().negative().with { He() } } } },
      She { Want { ToInfinitive { Eat().negative().with(He()) } } }, "She wants not to eat with him.")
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
    #expect(text(type(of: The { Phone() }.on { The { Table() } })) == text(type(of: Phone().the().on(Table().the()))))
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
