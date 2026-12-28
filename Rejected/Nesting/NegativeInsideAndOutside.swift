// *She does not not buy it.
// expect: 否定は1つの節に1つだけです
import EnglishGrammarKit

let sentence = She { Buy { It() }.negative() }.negative()
