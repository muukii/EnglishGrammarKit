// *She will can go.
// expect: 助動詞は1つの節に1つだけです
import EnglishGrammarKit

let sentence =
  Go(subject: She()).modal(Can()).modal(Will())
