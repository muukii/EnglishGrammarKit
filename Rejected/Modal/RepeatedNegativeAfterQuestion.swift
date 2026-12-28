// *Can’t she not go?
// expect: 否定は1つの節に1つだけです
import EnglishGrammarKit

let sentence = Go(subject: She()).negative().modal(Can()).question().negative(.contracted)
