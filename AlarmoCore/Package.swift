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
        .library(name: "AlarmoCore", targets: ["AlarmoCore"]),
        .library(name: "AlarmoIntents", targets: ["AlarmoIntents"])
    ],
    targets: [
        .target(
            name: "AlarmoCore",
            path: "Sources/AlarmoCore"
        ),
        .target(
            name: "AlarmoIntents",
            dependencies: ["AlarmoCore"],
            path: "Sources/AlarmoIntents"
        ),
        .testTarget(
            name: "AlarmoCoreTests",
            dependencies: ["AlarmoCore"],
            path: "Tests/AlarmoCoreTests"
        )
    ]
)
