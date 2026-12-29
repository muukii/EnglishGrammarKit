// *Can’t she not go?
// expect: 否定は1つの節に1つだけです
import EnglishGrammarKit

let sentence = She { Go() }.negative().modal(Can()).question().negative(.contracted)
