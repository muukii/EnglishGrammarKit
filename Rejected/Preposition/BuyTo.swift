// *She bought a book to him.
// expect: buy の受け手は to ではなく for
import EnglishGrammarKit

let sentence =
  She { Buy { A { Book() } } }.to { He() }
