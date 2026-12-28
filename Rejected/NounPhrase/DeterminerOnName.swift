// *my Mu
// expect: 人の名前に冠詞や所有格は付けません
import SentenceKit

struct Emma: Name { static let word = Word("Emma") }

let sentence =
  Emma().my()
