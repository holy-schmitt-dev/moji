// swift-tools-version: 6.0
// Pure logic shared with the Xcode app target, so `swift test` can cover it.
// The app builds these same files through its synchronized Moji folder.

import PackageDescription

let package = Package(
    name: "MojiCore",
    platforms: [.macOS("26.0")],
    products: [
        .library(name: "MojiCore", targets: ["MojiCore"])
    ],
    targets: [
        .target(name: "MojiCore", path: "Moji/Core"),
        .testTarget(name: "MojiCoreTests", dependencies: ["MojiCore"], path: "Tests/MojiCoreTests")
    ]
)
