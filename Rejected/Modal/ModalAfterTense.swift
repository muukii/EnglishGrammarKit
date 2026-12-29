// *She can went.
// expect: 時制か助動詞が、もう決まっています
import EnglishGrammarKit

let sentence =
  She { Go() }.tense(Past()).modal(Can())
