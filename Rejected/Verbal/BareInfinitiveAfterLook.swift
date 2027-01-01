// *All he does looks treat you
// expect: この動詞のすぐ後ろに、動詞の原形は続けられません
import EnglishGrammarKit

let sentence = All().that(.omitted) { all in He { Do { all } } }.predicate { Look { Treat { You() } } }
