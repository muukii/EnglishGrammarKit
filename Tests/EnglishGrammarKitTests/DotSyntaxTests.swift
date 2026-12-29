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
    #expect(text(She { Work() }.tense(.past(Last { Night() }))) == "She worked last night.")
    #expect(same(She { Work() }.tense(.past(.yesterday)), She { Work() }.tense(Past(Yesterday()))))
    #expect(same(She { Work() }.tense(.past(.today)), She { Work() }.tense(Past(Today()))))
    #expect(same(She { Work() }.tense(.present(Every { Day() })), She { Work() }.tense(Present(Every { Day() }))))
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
    #expect(text(Be(subject: She(), complement: .happy)) == "She is happy.")
    #expect(text(She { Buy { A { Phone().adjective(.old) } } }) == "She buys an old phone.")
    #expect(type(of: Phone().adjective(.old)) == type(of: Phone().old()))
    #expect(same(Be(subject: She(), complement: .good), Be(subject: She(), complement: Good())))
    #expect(same(Be(subject: She(), complement: .great), Be(subject: She(), complement: Great())))
    #expect(same(Be(subject: She(), complement: .beautiful), Be(subject: She(), complement: Beautiful())))
    #expect(same(Be(subject: She(), complement: .interesting), Be(subject: She(), complement: Interesting())))
    #expect(same(Be(subject: She(), complement: .stressful), Be(subject: She(), complement: Stressful())))
    #expect(same(Be(subject: She(), complement: .happy), Be(subject: She(), complement: Happy())))
    #expect(same(Be(subject: She(), complement: .busy), Be(subject: She(), complement: Busy())))
    #expect(same(Be(subject: She(), complement: .tired), Be(subject: She(), complement: Tired())))
    #expect(same(Be(subject: She(), complement: .big), Be(subject: She(), complement: Big())))
    #expect(same(Be(subject: She(), complement: .small), Be(subject: She(), complement: Small())))
    #expect(same(Be(subject: She(), complement: .old), Be(subject: She(), complement: Old())))
    #expect(same(Be(subject: She(), complement: .new), Be(subject: She(), complement: New())))
    #expect(same(Be(subject: She(), complement: .young), Be(subject: She(), complement: Young())))
    #expect(same(Be(subject: She(), complement: .red), Be(subject: She(), complement: Red())))
    #expect(same(Be(subject: She(), complement: .blue), Be(subject: She(), complement: Blue())))
    #expect(same(Be(subject: She(), complement: .black), Be(subject: She(), complement: Black())))
    #expect(same(Be(subject: She(), complement: .tall), Be(subject: She(), complement: Tall())))
    #expect(same(Be(subject: She(), complement: .married), Be(subject: She(), complement: Married())))
    #expect(same(Be(subject: She(), complement: .possible), Be(subject: She(), complement: Possible())))
    #expect(same(Be(subject: She(), complement: .necessary), Be(subject: She(), complement: Necessary())))
    #expect(same(Be(subject: She(), complement: .asleep), Be(subject: She(), complement: Asleep())))
    #expect(same(Be(subject: She(), complement: .awake), Be(subject: She(), complement: Awake())))
    #expect(same(Be(subject: She(), complement: .afraid), Be(subject: She(), complement: Afraid())))
  }

  @Test func pronouns() {
    #expect(text(Buy(subject: .she, object: .it)) == "She buys it.")
    #expect(text(She { Work() }.with(.he)) == "She works with him.")
    #expect(text(Be(subject: .formalIt, complement: .great, to: Watch(object: .it))) == "It is great to watch it.")
    #expect(same(Like(subject: .i, object: .i), Like(subject: I(), object: I())))
    #expect(same(Like(subject: .you, object: .you), Like(subject: You(), object: You())))
    #expect(same(Like(subject: .he, object: .he), Like(subject: He(), object: He())))
    #expect(same(Like(subject: .she, object: .she), Like(subject: She(), object: She())))
    #expect(same(Like(subject: .it, object: .it), Like(subject: It(), object: It())))
    #expect(same(Like(subject: .we, object: .we), Like(subject: We(), object: We())))
    #expect(same(Like(subject: .they, object: .they), Like(subject: They(), object: They())))
    #expect(same(Like(subject: .youPlural, object: .youPlural), Like(subject: YouPlural(), object: YouPlural())))
    #expect(same(Like(subject: .theySingular, object: .theySingular), Like(subject: TheySingular(), object: TheySingular())))
    #expect(same(Like(subject: .theyThings, object: .theyThings), Like(subject: TheyThings(), object: TheyThings())))
    #expect(same(Like(subject: .someone, object: .someone), Like(subject: Someone(), object: Someone())))
    #expect(same(Like(subject: .all, object: .all), Like(subject: All(), object: All())))
    #expect(same(Like(subject: .something, object: .something), Like(subject: Something(), object: Something())))
  }

  @Test func nounsThatStandAlone() {
    #expect(text(She { Go() }.to(.school)) == "She goes to school.")
    #expect(text(Listen(subject: .she, to: .music)) == "She listens to music.")
    #expect(same(Like(subject: She(), object: .water), Like(subject: She(), object: Water())))
    #expect(same(Like(subject: She(), object: .coffee), Like(subject: She(), object: Coffee())))
    #expect(same(Like(subject: She(), object: .music), Like(subject: She(), object: Music())))
    #expect(same(Like(subject: She(), object: .english), Like(subject: She(), object: English())))
  }

  @Test func wordsFromOutside() {
    #expect(text(She { Work() }.manner(.loudly)) == "She loudly works.")
  }
}

private struct Loudly: MannerAdverb { static let text = "loudly" }
extension MannerAdverb where Self == Loudly { fileprivate static var loudly: Self { Loudly() } }
