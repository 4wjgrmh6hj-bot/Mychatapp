// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ChatApp",
    platforms: [.iOS(.v15)],
    targets: [
        .executableTarget(
            name: "ChatApp",
            path: "."
        )
    ]
)
