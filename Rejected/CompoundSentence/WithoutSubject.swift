// *Buy gifts, but she is busy.
// expect: 主語のある文どうしです
import SentenceKit

let sentence =
  Buy(object: Gift().plural()).but(Be(subject: She(), complement: Busy()))
