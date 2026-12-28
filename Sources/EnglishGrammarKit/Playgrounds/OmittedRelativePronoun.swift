// 関係代名詞を省略できるかを、型で確かめる例です。
// 抜けているのが目的語なら省略でき、主語なら省略できません。
//
// Xcodeのcanvasで動きます。例はタブで切り替えられます。

#if canImport(Playgrounds)
internal import Playgrounds

// ○ 目的語が抜けている: a gift (that) you bought them
#Playground("a gift you bought them") {
  let gift = Gift().a().that(.omitted) { gift in
    You().predicate(Buy(indirectObject: TheySingular(), directObject: gift)).tense(Past())
  }
  let sentence = I().predicate(See(object: gift)).render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// ○ 前置詞の目的語が抜けている: the table (that) he left it on
#Playground("the table he left it on") {
  let table = Table().the().that(.omitted) { table in
    He().predicate(Leave(object: It())).tense(Past()).on(table)
  }
  let sentence = I().predicate(See(object: table)).render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// ○ 主語が抜けていても、that を書けば正しい: the man that left
#Playground("the man that left") {
  let man = Man().the().that { man in man.predicate(Leave()).tense(Past()) }
  let sentence = I().predicate(See(object: man)).render()

  print(sentence.text)
  print(sentence.tree.treeDescription)

  // × 主語が抜けているのに省略している: the man left
  // コメントを外すと「主格の関係代名詞は省略できません」というエラーになります。
  // let omitted = Man().the().that(.omitted) { man in man.predicate(Leave()).tense(Past()) }
}
#endif
