// *a friend to can help me
// expect: 主語や時制、助動詞は付きません
import EnglishGrammarKit

let sentence =
  Friend().a().to { $0.predicate(Help(object: I())).modal(Can()) }
