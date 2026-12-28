// *What did she pick up it?
// expect: 節に空いた場所がありません
import EnglishGrammarKit

let sentence =
  What { _ in PickUp(subject: She(), object: It()) }
