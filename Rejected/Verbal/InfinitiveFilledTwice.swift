// *a book to read it
// expect: a book to read it のように、二重に書いていませんか
import EnglishGrammarKit

let sentence =
  Book().a().to { _ in Read(object: It()) }
