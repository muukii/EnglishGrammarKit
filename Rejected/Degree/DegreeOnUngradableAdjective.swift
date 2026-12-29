// *He is very married
// expect: この形容詞には程度がない
import EnglishGrammarKit

let sentence = He { Be { Married().degree { Very() } } }
