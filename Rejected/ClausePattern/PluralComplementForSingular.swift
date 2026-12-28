// *She is teachers.
// expect: 主語の人が単数なら
import SentenceKit

let sentence =
  Be(subject: She(), complement: Teacher().plural())
