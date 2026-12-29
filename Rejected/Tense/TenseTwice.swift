// *She goes went.
// expect: 時制は1つの節に1回だけ付けます
import EnglishGrammarKit

let sentence =
  She { Go() }.tense(Present()).tense(Past())
