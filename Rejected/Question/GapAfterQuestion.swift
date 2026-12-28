// *What, made from a yes/no question
// expect: 疑問文にしたあとで、場所は空けられません
import EnglishGrammarKit

let sentence =
  What { Talk(subject: She()).question().about($0) }
