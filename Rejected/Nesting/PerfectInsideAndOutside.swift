// *She has have bought it.
// expect: 完了形は1つの節に1つだけです
import EnglishGrammarKit

let sentence = She { Buy { It() }.perfect() }.perfect()
