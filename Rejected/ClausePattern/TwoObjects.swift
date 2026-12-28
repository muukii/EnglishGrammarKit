// *She used him a book.
// expect: 第4文型 SVOO では使えません
import EnglishGrammarKit

let sentence =
  Use(subject: She(), indirectObject: He(), directObject: Book().a())
