// *She can went.
// expect: 時制か助動詞が、もう決まっています
import SentenceKit

let sentence =
  Go(subject: She()).tense(Past()).modal(Can())
