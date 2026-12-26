// *She discussed about the movie.
// expect: about は要りません
import SentenceKit

let sentence =
  Discuss(subject: she, object: it).about(movie.the())
