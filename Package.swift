// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "EnglishGrammarKit",
  platforms: [
    .iOS(.v17),
    .macOS(.v14),
  ],
  products: [
    .library(name: "EnglishGrammarKit", targets: ["EnglishGrammarKit"])
  ],
  targets: [
    .target(name: "EnglishGrammarKit"),
    .testTarget(name: "EnglishGrammarKitTests", dependencies: ["EnglishGrammarKit"]),
  ]
)
