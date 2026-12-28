// *She arrived to the city.
// expect: arrive には to ではなく at か in
import SentenceKit

let sentence =
  Arrive(subject: She()).to(City().the())
