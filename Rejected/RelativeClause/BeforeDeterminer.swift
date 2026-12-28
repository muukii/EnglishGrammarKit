// *man who left, without a determiner
// expect: 可算名詞の単数には a / the / my などが必要です
import SentenceKit

let sentence =
  Man().who { man in Leave(subject: man) }
