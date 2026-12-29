import Foundation
import EnglishGrammarKit
import Testing

@Suite struct RenderingTests {

  private let sentence = She { PickUp { It() } }.negative(.contracted).tense(Past()).render()

  @Test func tokensPointIntoTheText() {
    #expect(sentence.text == "She didn't pick it up.")
    #expect(sentence.tokens.map(\.text) == ["She", "did", "n't", "pick", "it", "up"])
    for token in sentence.tokens {
      let start = sentence.text.index(sentence.text.startIndex, offsetBy: token.range.lowerBound)
      let end = sentence.text.index(sentence.text.startIndex, offsetBy: token.range.upperBound)
      #expect(sentence.text[start..<end] == token.text)
    }
  }

  @Test func aSeparatedVerbIsOneNode() {
    let pick = sentence.node(containing: sentence.tokens[3])
    #expect(pick == sentence.node(containing: sentence.tokens[5]))
    #expect(pick?.text == "pick … up")
    #expect(pick?.role == .root)
    #expect(sentence.head(of: sentence.tokens[3]) == nil)
    #expect(sentence.head(of: sentence.tokens[4]) == pick)
  }

  @Test func codable() throws {
    let data = try JSONEncoder().encode(sentence)
    #expect(try JSONDecoder().decode(Rendering.self, from: data) == sentence)
  }

  /// A place that the verb needs is a place, and "to" in "listen to" isn't.
  @Test func requiredPhrases() {
    func role(of word: String, in rendering: Rendering) -> Role? {
      rendering.tree.first { $0.text == word }?.role
    }
    #expect(
      role(
        of: "on",
        in: She {
          Put {
            It()
            On { The { Table() } }
          }
        }.render()) == .place)
    #expect(role(of: "on", in: It { Be { On { The { Table() } } } }.render()) == .place)
    #expect(role(of: "to", in: She { Listen { To { Music() } } }.render()) == .prepositionalPhrase)
    #expect(
      role(
        of: "to",
        in: She {
          Give {
            It()
            To { He() }
          }
        }.render()) == .prepositionalPhrase)
  }
}
