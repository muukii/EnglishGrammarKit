// *She can bought it.
// expect: 助動詞の後ろは原形です
import SentenceKit

let sentence =
  Buy(subject: She(), object: It()).modal(Can()).tense(Past())
