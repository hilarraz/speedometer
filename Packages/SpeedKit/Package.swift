// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SpeedKit",
    // macOS is only there for `swift test`, which runs on the Mac.
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [.library(name: "SpeedKit", targets: ["SpeedKit"])],
    targets: [
        .target(name: "SpeedKit"),
        .testTarget(name: "SpeedKitTests", dependencies: ["SpeedKit"]),
    ]
)
