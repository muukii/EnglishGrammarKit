// *He runs very quickly as he can
// expect: very は、比べる節を取れません
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { Very { He { Can() } } } }
