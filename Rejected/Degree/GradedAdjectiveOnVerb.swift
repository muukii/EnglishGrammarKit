// *He runs very tall
// expect: 形容詞は動詞にかかりません
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Tall().degree { Very() } }
