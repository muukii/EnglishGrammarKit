// *All he likes is treat you
// expect: be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです
import EnglishGrammarKit

let sentence = All().that(.omitted) { all in He { Like { all } } }.predicate { Be { Treat { You() } } }
