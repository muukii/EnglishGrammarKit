// *What, made from a yes/no question
// expect: 疑問文にしたあとで、場所は空けられません
import EnglishGrammarKit

let sentence =
  What { thing in She { Talk() }.question().about { thing } }
