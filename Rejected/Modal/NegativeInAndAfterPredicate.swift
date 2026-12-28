// *She does not not go.
// expect: 否定は1つの節に1つだけです
import EnglishGrammarKit

let sentence =
  She().predicate(Go().negative()).negative()
