// *She bought a book to him.
// expect: buy の受け手は to ではなく for
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: Book().a()).to(He())
