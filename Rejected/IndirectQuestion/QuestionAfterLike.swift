// *I like what she bought, with what as a question word
// expect: like は間接疑問文を取りません
import EnglishGrammarKit

let sentence =
  I { Like { What { thing in She { Buy { thing } } }.tense(.past) } }
