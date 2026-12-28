// *She he buys a phone.
// expect: 述語の中に、主語は書きません
import EnglishGrammarKit

let sentence =
  She().predicate(Buy(subject: He(), object: Phone().a()))
