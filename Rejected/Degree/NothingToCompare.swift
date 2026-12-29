// *He runs as quickly as (nothing)
// expect: As の { } の中には、比べる節を1つ書きます
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { As { } } }
