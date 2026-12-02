// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipimgInfo",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "ClipboardBridge"),
        .executableTarget(name: "ClipimgInfo", dependencies: ["ClipboardBridge"]),
        .executableTarget(name: "ClipboardFixture"),
        .testTarget(name: "ClipboardBridgeTests", dependencies: ["ClipboardBridge", "ClipboardFixture"]),
    ]
)
