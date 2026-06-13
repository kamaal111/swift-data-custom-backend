// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SwiftDataCustomBackendApp",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "SwiftDataCustomBackendApp", targets: ["SwiftDataCustomBackendApp"])
    ],
    targets: [
        .target(
            name: "SwiftDataCustomBackendApp",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency")
            ],
        )

    ],
    swiftLanguageModes: [.v6]
)
