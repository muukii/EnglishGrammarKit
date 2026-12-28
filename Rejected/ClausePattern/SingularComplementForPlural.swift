// *They (several people) are a teacher.
// expect: 主語の人が複数なら
import SentenceKit

let sentence =
  Be(subject: They(), complement: Teacher().a())
