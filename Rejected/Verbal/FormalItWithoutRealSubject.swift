// *It is great, where it stands for nothing
// expect: 形式主語の it には、本当の主語が必要です
import EnglishGrammarKit

let sentence =
  FormalIt().predicate(Be(complement: Great()))
