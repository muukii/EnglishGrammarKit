// *She gave him a book to her.
// expect: 受け手は動詞の中に書きます
import EnglishGrammarKit

let sentence =
  Give(subject: She(), indirectObject: He(), directObject: Book().a()).to(She())
