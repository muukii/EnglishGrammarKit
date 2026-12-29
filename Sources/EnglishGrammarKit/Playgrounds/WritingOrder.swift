// 書く順が違っても、同じ文なら同じ型になることを確かめる例です。
//
// Xcodeのcanvasで動きます。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("書く順とtypeの順") {
  // old を a の中に、時制を副詞の先に書く
  var sentence = She {
    Buy {
      A {
        Phone().old()
      }
    }
  }
  .tense(.past)
  .manner(.quickly)

  print(sentence.render().text)

  // old を a の外に、副詞を時制の先に書く。同じ型なので、代入できる
  sentence = She {
    Buy {
      A {
        Phone()
      }
      .old()
    }
  }
  .manner(.quickly)
  .tense(.past)

  print(sentence.render().text)

  // 時制、主語、述語の順に並び、a が old の外側にある
  print(type(of: sentence))
}
#endif
