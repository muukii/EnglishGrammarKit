import Testing

import EnglishGrammarKit

private func text(_ sentence: some Sentence) -> String { sentence.render().text }

/// Both spellings of a sentence have one type, so the second argument only compiles if they agree.
private func same<S: Sentence>(_ dot: S, _ word: S) -> Bool { text(dot) == text(word) }

/// A dot such as `.tense(.past)` is another way to write `.tense(Past())`.
@Suite struct DotSyntaxTests {
  @Test func tenses() {
    #expect(text(She { Work() }.tense(.present)) == "She works.")
    #expect(text(She { Work() }.tense(.past)) == "She worked.")
    #expect(text(She { Work() }.question().tense(.past)) == "Did she work?")
    #expect(same(She { Work() }.tense(.present), She { Work() }.tense(Present())))
    #expect(same(She { Work() }.tense(.past), She { Work() }.tense(Past())))
  }

  @Test func tensesWithATime() {
    #expect(text(She { Work() }.tense(.past(.yesterday))) == "She worked yesterday.")
    #expect(text(She { Work() }.tense(.present(.today))) == "She works today.")
    #expect(text(She { Work() }.tense(.past { Last { Night() } })) == "She worked last night.")
    #expect(same(She { Work() }.tense(.past(.yesterday)), She { Work() }.tense(Past(Yesterday()))))
    #expect(same(She { Work() }.tense(.past(.today)), She { Work() }.tense(Past(Today()))))
    #expect(same(She { Work() }.tense(.present { Every { Day() } }), She { Work() }.tense(Present { Every { Day() } })))
  }

  @Test func modals() {
    #expect(text(She { Work() }.modal(.can).question()) == "Can she work?")
    #expect(text(She { Work() }.question().modal(.can)) == "Can she work?")
    #expect(same(She { Work() }.modal(.can), She { Work() }.modal(Can())))
    #expect(same(She { Work() }.modal(.could), She { Work() }.modal(Could())))
    #expect(same(She { Work() }.modal(.will), She { Work() }.modal(Will())))
    #expect(same(She { Work() }.modal(.would), She { Work() }.modal(Would())))
    #expect(same(She { Work() }.modal(.may), She { Work() }.modal(May())))
    #expect(same(She { Work() }.modal(.might), She { Work() }.modal(Might())))
    #expect(same(She { Work() }.modal(.must), She { Work() }.modal(Must())))
    #expect(same(She { Work() }.modal(.should), She { Work() }.modal(Should())))
  }

  @Test func adverbs() {
    #expect(text(She { Work() }.manner(.quickly, at: .end)) == "She works quickly.")
    #expect(same(She { Work() }.manner(.quickly), She { Work() }.manner(Quickly())))
    #expect(same(She { Work() }.manner(.slowly), She { Work() }.manner(Slowly())))
    #expect(same(She { Work() }.manner(.quietly), She { Work() }.manner(Quietly())))
    #expect(same(She { Work() }.manner(.carefully), She { Work() }.manner(Carefully())))
    #expect(same(She { Work() }.manner(.well), She { Work() }.manner(Well())))
    #expect(same(She { Work() }.manner(.hard), She { Work() }.manner(Hard())))
    #expect(same(She { Work() }.frequency(.always), She { Work() }.frequency(Always())))
    #expect(same(She { Work() }.frequency(.usually), She { Work() }.frequency(Usually())))
    #expect(same(She { Work() }.frequency(.often), She { Work() }.frequency(Often())))
    #expect(same(She { Work() }.focus(.also), She { Work() }.focus(Also())))
    #expect(same(She { Work() }.place(.here), She { Work() }.place(Here())))
    #expect(same(She { Work() }.place(.there), She { Work() }.place(There())))
    #expect(same(She { Go() }.place(.home), She { Go() }.place(Home())))
  }

  @Test func degrees() {
    #expect(text(She { Work() }.adverb { Quickly().degree { .very } }) == "She works very quickly.")
    #expect(type(of: Quickly().degree { .very }) == type(of: Quickly().degree { Very() }))
  }

  @Test func adjectives() {
    #expect(text(She { Buy { A { Phone().adjective(.old) } } }) == "She buys an old phone.")
    #expect(type(of: Phone().adjective(.old)) == type(of: Phone().old()))
    #expect(type(of: Phone().adjective(.good)) == type(of: Phone().adjective(Good())))
    #expect(type(of: Phone().adjective(.great)) == type(of: Phone().adjective(Great())))
    #expect(type(of: Phone().adjective(.beautiful)) == type(of: Phone().adjective(Beautiful())))
    #expect(type(of: Phone().adjective(.interesting)) == type(of: Phone().adjective(Interesting())))
    #expect(type(of: Phone().adjective(.stressful)) == type(of: Phone().adjective(Stressful())))
    #expect(type(of: Phone().adjective(.happy)) == type(of: Phone().adjective(Happy())))
    #expect(type(of: Phone().adjective(.busy)) == type(of: Phone().adjective(Busy())))
    #expect(type(of: Phone().adjective(.tired)) == type(of: Phone().adjective(Tired())))
    #expect(type(of: Phone().adjective(.big)) == type(of: Phone().adjective(Big())))
    #expect(type(of: Phone().adjective(.small)) == type(of: Phone().adjective(Small())))
    #expect(type(of: Phone().adjective(.old)) == type(of: Phone().adjective(Old())))
    #expect(type(of: Phone().adjective(.new)) == type(of: Phone().adjective(New())))
    #expect(type(of: Phone().adjective(.young)) == type(of: Phone().adjective(Young())))
    #expect(type(of: Phone().adjective(.red)) == type(of: Phone().adjective(Red())))
    #expect(type(of: Phone().adjective(.blue)) == type(of: Phone().adjective(Blue())))
    #expect(type(of: Phone().adjective(.black)) == type(of: Phone().adjective(Black())))
    #expect(type(of: Phone().adjective(.tall)) == type(of: Phone().adjective(Tall())))
    #expect(type(of: Phone().adjective(.married)) == type(of: Phone().adjective(Married())))
    #expect(type(of: Phone().adjective(.possible)) == type(of: Phone().adjective(Possible())))
    #expect(type(of: Phone().adjective(.necessary)) == type(of: Phone().adjective(Necessary())))
  }

  /// `Make` is the one verb whose parts have names, and there a word can be a dot.
  @Test func pronouns() {
    #expect(text(She { Make(object: .he, complement: A { Teacher() }) }) == "She makes him a teacher.")
    let team = A { Team() }
    #expect(type(of: Make(object: .i, complement: team)) == type(of: Make(object: I(), complement: team)))
    #expect(type(of: Make(object: .you, complement: team)) == type(of: Make(object: You(), complement: team)))
    #expect(type(of: Make(object: .he, complement: team)) == type(of: Make(object: He(), complement: team)))
    #expect(type(of: Make(object: .she, complement: team)) == type(of: Make(object: She(), complement: team)))
    #expect(type(of: Make(object: .it, complement: team)) == type(of: Make(object: It(), complement: team)))
    #expect(type(of: Make(object: .we, complement: team)) == type(of: Make(object: We(), complement: team)))
    #expect(type(of: Make(object: .they, complement: team)) == type(of: Make(object: They(), complement: team)))
    #expect(
      type(of: Make(object: .youPlural, complement: team)) == type(of: Make(object: YouPlural(), complement: team)))
    #expect(
      type(of: Make(object: .theySingular, complement: team))
        == type(of: Make(object: TheySingular(), complement: team)))
    #expect(
      type(of: Make(object: .theyThings, complement: team)) == type(of: Make(object: TheyThings(), complement: team)))
    #expect(type(of: Make(object: .someone, complement: team)) == type(of: Make(object: Someone(), complement: team)))
    #expect(type(of: Make(object: .all, complement: team)) == type(of: Make(object: All(), complement: team)))
    #expect(
      type(of: Make(object: .something, complement: team)) == type(of: Make(object: Something(), complement: team)))
  }

  @Test func nounsThatStandAlone() {
    #expect(text(She { Make(indirectObject: .he, directObject: .coffee) }) == "She makes him coffee.")
    #expect(
      type(of: Make(indirectObject: .he, directObject: .water))
        == type(of: Make(indirectObject: He(), directObject: Water())))
    #expect(
      type(of: Make(indirectObject: .he, directObject: .coffee))
        == type(of: Make(indirectObject: He(), directObject: Coffee())))
    #expect(
      type(of: Make(indirectObject: .he, directObject: .music))
        == type(of: Make(indirectObject: He(), directObject: Music())))
    #expect(
      type(of: Make(indirectObject: .he, directObject: .english))
        == type(of: Make(indirectObject: He(), directObject: English())))
  }

  @Test func wordsFromOutside() {
    #expect(text(She { Work() }.manner(.loudly)) == "She loudly works.")
  }
}

private struct Loudly: MannerAdverb { static let text = "loudly" }
extension MannerAdverb where Self == Loudly { fileprivate static var loudly: Self { Loudly() } }
