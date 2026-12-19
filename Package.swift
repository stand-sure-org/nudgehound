// swift-tools-version: 6.0
import PackageDescription

let strict: [SwiftSetting] = [.unsafeFlags(["-warnings-as-errors"])]

var products: [Product] = [
    .library(name: "NudgeHoundCore", targets: ["NudgeHoundCore"]),
]

var targets: [Target] = [
    .target(name: "NudgeHoundCore", swiftSettings: strict),
    .testTarget(
        name: "NudgeHoundCoreTests",
        dependencies: ["NudgeHoundCore"],
        exclude: ["Approved"],
        swiftSettings: strict
    ),
]

#if os(macOS)
products.append(.executable(name: "NudgeHound", targets: ["NudgeHound"]))
targets.append(.executableTarget(name: "NudgeHound", dependencies: ["NudgeHoundCore"], swiftSettings: strict))
#endif

let package = Package(
    name: "NudgeHound",
    platforms: [.macOS(.v14)],
    products: products,
    targets: targets
)
