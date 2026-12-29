// *She bought an as old phone
// expect: as … as は、このままでは名詞の前に置けません
import EnglishGrammarKit

let sentence = She { Buy { A { Phone().adjective { Old().degree { As() } } } } }
