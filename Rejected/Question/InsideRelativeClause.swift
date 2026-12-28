// *the phone that did he leave
// expect: 疑問文の語順になりません
import SentenceKit

let sentence =
  phone.the().that { phone in Leave(subject: he, object: phone).question() }
