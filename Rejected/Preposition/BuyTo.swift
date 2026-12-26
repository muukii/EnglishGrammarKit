// *She bought a book to him.
// expect: buy の受け手は to ではなく for
import SentenceKit

let sentence =
  Buy(subject: she, object: book.a()).to(he)
