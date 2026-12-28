// *Buy gifts is stressful.
// expect: 動詞句のままでは、主語や目的語になれません
import SentenceKit

let sentence =
  Be(subject: Buy(object: Gift().plural()), complement: Stressful())
