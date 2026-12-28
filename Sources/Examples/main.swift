// 関係代名詞を省略できるかを、型で確かめる例です。
// 抜けているのが目的語なら省略でき、主語なら省略できません。
import SentenceKit

// ○ 目的語が抜けている: a gift (that) you bought them
let omittedObject = Gift().a().that(.omitted) { gift in
  Buy(subject: You(), indirectObject: TheySingular(), directObject: gift).tense(Past())
}
print(See(subject: I(), object: omittedObject).render().text)

// ○ 前置詞の目的語が抜けている: the table (that) he left it on
let omittedPrepositionObject = Table().the().that(.omitted) { table in
  Leave(subject: He(), object: It()).tense(Past()).on(table)
}
print(See(subject: I(), object: omittedPrepositionObject).render().text)

// ○ 主語が抜けていても、that を書けば正しい: the man that left
let writtenSubject = Man().the().that { man in Leave(subject: man).tense(Past()) }
print(See(subject: I(), object: writtenSubject).render().text)

// × 主語が抜けているのに省略している: the man left
// コメントを外すと「主格の関係代名詞は省略できません」というエラーになります。
// let omittedSubject = Man().the().that(.omitted) { man in Leave(subject: man).tense(Past()) }
