// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "SentenceKit",
  products: [
    .library(name: "SentenceKit", targets: ["SentenceKit"])
  ],
  targets: [
    .target(name: "SentenceKit"),
    .testTarget(name: "SentenceKitTests", dependencies: ["SentenceKit"]),
  ]
)
