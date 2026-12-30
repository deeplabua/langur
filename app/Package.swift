// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Langur",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "LangurCore"),
        .executableTarget(name: "Langur", dependencies: ["LangurCore"]),
        .testTarget(name: "LangurCoreTests", dependencies: ["LangurCore"]),
    ]
)
