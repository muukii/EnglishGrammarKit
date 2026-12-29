// *All he does it on is treat you
// expect: be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです
import EnglishGrammarKit

let sentence = All().that(.omitted) { all in He { Do { It() } }.on { all } }.predicate { Be { Treat { You() } } }
