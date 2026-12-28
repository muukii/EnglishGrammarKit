// *What did she buys?
// expect: 時制は1つの節に1回だけ付けます
import EnglishGrammarKit

let sentence =
  What { Buy(subject: She(), object: $0).tense(Present()) }.tense(Past())
