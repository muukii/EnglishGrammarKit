// *She can bought it.
// expect: 助動詞の後ろは原形です
import EnglishGrammarKit

let sentence =
  She { Buy { It() } }.modal(Can()).tense(Past())
