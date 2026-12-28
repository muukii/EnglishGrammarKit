import SentenceKit
import Testing

@Suite struct GiftSentenceTests {
  @Test func fullSentence() {
    let sentence =
      Be(subject: Gerund(Buy(object: gift.plural())), complement: .stressful)
      .modal(.can)
      .but(
        Be(
          subject: .it, complement: .great,
          to: Watch(
            object: someone,
            complement: Open(
              object: gift.a().that(.omitted) {
                Buy(subject: you, indirectObject: theySingular, directObject: $0).perfect(.contracted)
              })
          )
          .purpose(See(object: reaction.their()))
        )
        .modal(.can)
        .focus(.also)
      )
      .render()
    #expect(
      sentence.text
        == "Buying gifts can be stressful, but it can also be great to watch someone open a gift you've bought them to see their reaction."
    )
    print(sentence.tree.treeDescription)
  }
}
