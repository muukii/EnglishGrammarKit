// *This phone is great to watch movies.
// expect: 主語は、形式主語の FormalIt() です
import SentenceKit

let sentence =
  Be(subject: Phone().this(), complement: Great(), to: Watch(object: Movie().plural()))
