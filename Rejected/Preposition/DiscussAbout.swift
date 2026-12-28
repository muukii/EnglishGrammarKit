// *She discussed about the movie.
// expect: about は要りません
import SentenceKit

let sentence =
  Discuss(subject: She(), object: It()).about(Movie().the())
