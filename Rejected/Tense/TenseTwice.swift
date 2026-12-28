// *She goes went.
// expect: 時制は1つの節に1回だけ付けます
import SentenceKit

let sentence =
  Go(subject: She()).tense(Present()).tense(Past())
