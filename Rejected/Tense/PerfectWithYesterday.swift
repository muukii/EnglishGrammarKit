// *She has bought it yesterday.
// expect: yesterday は過去形と一緒に使います
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: It()).perfect().tense(Present(Yesterday()))
