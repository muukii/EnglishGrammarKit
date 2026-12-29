// *This phone is great to watch movies.
// expect: 主語は、形式主語の FormalIt() です
import EnglishGrammarKit

let sentence =
  Phone().this().predicate { Be { Great(); ToInfinitive { Watch { Movie().plural() } } } }
