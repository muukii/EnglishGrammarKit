// *She is treat you, with the subject as an argument
// expect: be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです
import EnglishGrammarKit

let sentence = Be(subject: She(), complement: Treat(object: You()))
