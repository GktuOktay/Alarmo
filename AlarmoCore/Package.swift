// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AlarmoCore",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10),
        .macOS(.v14)
    ],
    products: [
        .library(name: "AlarmoCore", targets: ["AlarmoCore"])
    ],
    targets: [
        .target(
            name: "AlarmoCore",
            path: "Sources/AlarmoCore"
        ),
        .testTarget(
            name: "AlarmoCoreTests",
            dependencies: ["AlarmoCore"],
            path: "Tests/AlarmoCoreTests"
        )
    ]
)
