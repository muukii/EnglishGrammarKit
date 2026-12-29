// 関係代名詞を省略できるかを、型で確かめる例です。
// 抜けているのが目的語なら省略でき、主語なら省略できません。
//
// Xcodeのcanvasで動きます。例はタブで切り替えられます。

#if canImport(Playgrounds)
internal import Playgrounds

// ○ 目的語が抜けている: a gift (that) you bought them
#Playground("a gift you bought them") {
  let gift = A {
    Gift()
  }
  .that(.omitted) { gift in
    You {
      Buy {
        TheySingular()
        gift
      }
    }
    .tense(.past)
  }

  let sentence = I {
    See {
      gift
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// ○ 前置詞の目的語が抜けている: the table (that) he left it on
#Playground("the table he left it on") {
  let table = The {
    Table()
  }
  .that(.omitted) { table in
    He {
      Leave {
        It()
      }
    }
    .tense(.past)
    .on {
      table
    }
  }

  let sentence = I {
    See {
      table
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// ○ 主語が抜けていても、that を書けば正しい: the man that left
#Playground("the man that left") {
  let man = The {
    Man()
  }
  .that { man in
    man {
      Leave()
    }
    .tense(.past)
  }

  let sentence = I {
    See {
      man
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)

  // × 主語が抜けているのに省略している: the man left
  // コメントを外すと「主格の関係代名詞は省略できません」というエラーになります。
  // let omitted = The {
  //   Man()
  // }
  // .that(.omitted) { man in
  //   man {
  //     Leave()
  //   }
  //   .tense(.past)
  // }
}
#endif
