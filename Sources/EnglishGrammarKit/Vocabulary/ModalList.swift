// 助動詞の一覧。否定の短縮形も書いています。may と might は、ふつう短縮しません。

/// できる、ありうる: It can be stressful.
public struct Can: Modal {
  public static let _forms = _ModalForms("can", contracted: ("can", "'t"), joinsNot: true)
  public init() {}
}
/// できた、ありうる
public struct Could: Modal {
  public static let _forms = _ModalForms("could", contracted: ("could", "n't"))
  public init() {}
}
/// だろう、するつもりだ
public struct Will: Modal {
  public static let _forms = _ModalForms("will", contracted: ("won", "'t"))
  public init() {}
}
/// だろう（控えめ）
public struct Would: Modal {
  public static let _forms = _ModalForms("would", contracted: ("would", "n't"))
  public init() {}
}
/// かもしれない、してもよい
public struct May: Modal {
  public static let _forms = _ModalForms("may", contracted: nil)
  public init() {}
}
/// かもしれない（控えめ）
public struct Might: Modal {
  public static let _forms = _ModalForms("might", contracted: nil)
  public init() {}
}
/// しなければならない、にちがいない
public struct Must: Modal {
  public static let _forms = _ModalForms("must", contracted: ("must", "n't"))
  public init() {}
}
/// したほうがよい、はずだ
public struct Should: Modal {
  public static let _forms = _ModalForms("should", contracted: ("should", "n't"))
  public init() {}
}

// MARK: - ドットで書く形
//
// .modal(.can) は .modal(Can()) と同じ型です。

extension Modal where Self == Can { public static var can: Self { Can() } }
extension Modal where Self == Could { public static var could: Self { Could() } }
extension Modal where Self == Will { public static var will: Self { Will() } }
extension Modal where Self == Would { public static var would: Self { Would() } }
extension Modal where Self == May { public static var may: Self { May() } }
extension Modal where Self == Might { public static var might: Self { Might() } }
extension Modal where Self == Must { public static var must: Self { Must() } }
extension Modal where Self == Should { public static var should: Self { Should() } }
