// *She gave him a book to her.
// expect: 受け手は引数の to: に書きます
import SentenceKit

let sentence =
  Give(subject: she, indirectObject: he, directObject: book.a()).to(she)
