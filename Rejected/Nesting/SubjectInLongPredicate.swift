// *The man he buys it.
// expect: 主語は1つの節に1つだけです
import EnglishGrammarKit

let sentence = The { Man() }.predicate { He { Buy { It() } } }
