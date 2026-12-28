// *Can she have have gone?
// expect: 完了形は1つの節に1つだけです
import EnglishGrammarKit

let sentence = Go(subject: She()).perfect().modal(Can()).question().perfect(.contracted)
