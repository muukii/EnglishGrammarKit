// *What, made from a yes/no question
// expect: 'question()'
import EnglishGrammarKit

let sentence =
  What { Talk(subject: She()).question().about($0) }
