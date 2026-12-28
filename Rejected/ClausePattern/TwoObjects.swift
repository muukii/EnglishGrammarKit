// *She used him a book.
// expect: indirectObject
import SentenceKit

let sentence =
  Use(subject: She(), indirectObject: He(), directObject: Book().a())
