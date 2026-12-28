// *She has has gone.
// expect: 完了形は1つの節に1つだけです
import EnglishGrammarKit

let sentence =
  She().predicate(Go().perfect()).perfect()
