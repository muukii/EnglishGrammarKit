// *Can she have have gone?
// expect: 完了形は1つの節に1つだけです
import EnglishGrammarKit

let sentence = She { Go() }.perfect().modal(Can()).question().perfect(.contracted)
