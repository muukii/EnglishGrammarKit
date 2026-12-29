// *a friend to can help me
// expect: 主語や時制、助動詞は付きません
import EnglishGrammarKit

let sentence =
  Friend().a().to { friend in friend { Help { I() } }.modal(Can()) }
