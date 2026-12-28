// *She talks about to buy a gift.
// expect: 前置詞の後ろに to 不定詞は置けません
import SentenceKit

let sentence =
  Talk(subject: She()).about(ToInfinitive(Buy(object: Gift().a())))
