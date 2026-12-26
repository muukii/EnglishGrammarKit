// *She goes yesterday.
// expect: yesterday
import SentenceKit

let sentence =
  Go(subject: She()).tense(.present(.yesterday))
