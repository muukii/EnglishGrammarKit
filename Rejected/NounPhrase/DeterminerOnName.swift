// *my Emma
// expect: 固有名詞に冠詞や所有格は付けません
import EnglishGrammarKit

struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }

let sentence =
  My { Emma() }
