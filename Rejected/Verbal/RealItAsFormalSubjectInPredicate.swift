// *This phone is great to watch movies.
// expect: 形式主語の FormalIt() です
import EnglishGrammarKit

let sentence =
  Phone().this().predicate(Be(complement: Great(), to: Watch(object: Movie().plural())))
