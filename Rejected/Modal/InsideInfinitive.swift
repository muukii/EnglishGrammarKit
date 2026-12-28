// *She went to can study.
// expect: to 不定詞や動名詞の中に、助動詞は置けません
import SentenceKit

let sentence =
  Go(subject: She()).purpose(Study().modal(Can()))
