// *She gave him a book to her.
// expect: 受け手は動詞の中に書きます
import EnglishGrammarKit

let sentence =
  She { Give { He(); A { Book() } } }.to { She() }
