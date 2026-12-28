// *She gave him a book to her.
// expect: 受け手は引数の to: に書きます
import EnglishGrammarKit

let sentence =
  Give(subject: She(), indirectObject: He(), directObject: Book().a()).to(She())
