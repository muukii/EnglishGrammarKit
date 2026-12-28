// *She used him a book.
// expect: indirectObject
import EnglishGrammarKit

let sentence =
  Use(subject: She(), indirectObject: He(), directObject: Book().a())
