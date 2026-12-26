// *the phone that I saw the man that he left
// expect: 外側の名詞
import SentenceKit

let sentence =
  phone.the().that { phone in
    See(subject: man.the().that { _ in Leave(subject: he, object: phone) }, object: phone)
  }
