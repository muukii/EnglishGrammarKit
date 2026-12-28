// 書く順が違っても、同じ文なら同じ型になることを確かめる例です。
//
// Xcodeのcanvasで動きます。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("書く順とtypeの順") {
  // 入れ子で書く
  var sentence = She { Buy { A { Phone().old() } } }.tense(Past())
  print(sentence.render().text)

  // 引数で書く。同じ型なので、代入できる
  sentence = She().predicate(Buy(object: Phone().a().old())).tense(Past())
  print(sentence.render().text)

  // 動詞に主語も渡し、a を old のあとに書く。これも同じ型
  sentence = Buy(subject: She(), object: Phone().old().a()).tense(Past())
  print(sentence.render().text)

  // 時制、主語、述語の順に並び、a が old の外側にある
  print(type(of: sentence))
}
#endif
