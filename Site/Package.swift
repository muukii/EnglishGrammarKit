// swift-tools-version: 6.2

import PackageDescription

// ブラウザで動くサイトのPackageです。ライブラリのPackage.swiftを変えずに済むように、別にしています。
let package = Package(
  name: "GrammarSite",
  platforms: [.macOS(.v14)],
  dependencies: [.package(name: "EnglishGrammarKit", path: "..")],
  targets: [
    // 選んだ部品から文を作る。ブラウザのことは知らない。
    .target(name: "SentenceBuilder", dependencies: ["EnglishGrammarKit"]),
    // ブラウザから呼ぶ関数。wasmにするのはこれだけ。
    .executableTarget(
      name: "GrammarSite",
      dependencies: ["SentenceBuilder"],
      path: "Sources/Wasm",
      linkerSettings: [
        .unsafeFlags(
          ["-Xclang-linker", "-mexec-model=reactor", "-Xlinker", "--strip-all"],
          .when(platforms: [.wasi]))
      ]
    ),
    // 手元とActionsで、判定がコンパイラと合っているかを確かめる道具。
    .executableTarget(name: "site-tool", dependencies: ["SentenceBuilder"], path: "Sources/Tool"),
  ]
)
