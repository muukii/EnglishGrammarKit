// *What did she buys?
// expect: 時制は1つの節に1回だけ付けます
import EnglishGrammarKit

let sentence =
  What { thing in She { Buy { thing } }.tense(Present()) }.tense(Past())
