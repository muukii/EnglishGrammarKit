// *He runs as quickly as she is
// expect: be で終わる節と比べられるのは、形容詞です
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { As { She { Be() } } } }
