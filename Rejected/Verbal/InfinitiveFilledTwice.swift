// *a book to read it
// expect: a book to read it のように、二重に書いていませんか
import EnglishGrammarKit

let sentence =
  A { Book() }.to { _ in Read { It() } }
