// *She goes yesterday.
// expect: 過去形と一緒に使います
import EnglishGrammarKit

let sentence =
  She { Go() }.tense(Present(Yesterday()))
