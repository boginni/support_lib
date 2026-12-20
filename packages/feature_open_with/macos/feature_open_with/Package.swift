// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "feature_open_with",
  platforms: [
    .macOS("10.15")
  ],
  products: [
    .library(name: "feature-open-with", targets: ["feature_open_with"])
  ],
  dependencies: [],
  targets: [
    .target(
      name: "feature_open_with",
      dependencies: []
    )
  ]
)
