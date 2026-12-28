// *the phone that left (both are the phone)
// expect: 1つの節に1つだけです
import SentenceKit

let sentence =
  Phone().the().that { phone in Leave(subject: phone, object: phone) }
