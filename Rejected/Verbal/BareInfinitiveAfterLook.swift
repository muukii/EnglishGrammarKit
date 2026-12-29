// *All he does looks treat you
// expect: この動詞の中に、これは置けません
import EnglishGrammarKit

let sentence = All().that(.omitted) { all in He { Do { all } } }.predicate { Look { Treat { You() } } }
