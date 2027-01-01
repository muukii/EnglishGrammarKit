// *I know what she bought it.
// expect: 節に空いた場所がありません
import EnglishGrammarKit

let sentence =
  I { Know { What { _ in She { Buy { It() } } }.tense(.past) } }
