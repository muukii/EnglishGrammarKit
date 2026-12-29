// *He runs as quickly as does she run
// expect: 比べる節は、疑問文にできません
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { As { She { Run() }.question() } } }
