// *the phone that I saw the man that he left
// expect: 外側の名詞
import SentenceKit

let sentence =
  Phone().the().that { phone in
    See(subject: Man().the().that { _ in Leave(subject: He(), object: phone) }, object: phone)
  }
