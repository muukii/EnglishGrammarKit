// *She goes yesterday.
// expect: 過去形と一緒に使います
import SentenceKit

let sentence =
  Go(subject: she).tense(.present(.yesterday))
