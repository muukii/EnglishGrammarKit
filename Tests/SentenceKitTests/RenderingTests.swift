import Foundation
import SentenceKit
import Testing

@Suite struct RenderingTests {

  private let sentence = PickUp(subject: She(), object: It()).negative(.contracted).tense(Past()).render()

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
}
