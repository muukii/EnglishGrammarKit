// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "SentenceKit",
  platforms: [
    .iOS(.v17),
    .macOS(.v14),
  ],
  products: [
    .library(name: "SentenceKit", targets: ["SentenceKit"])
  ],
  targets: [
    .target(name: "SentenceKit"),
    .testTarget(name: "SentenceKitTests", dependencies: ["SentenceKit"]),
  ]
)
