// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "swift-sandbox",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-async-algorithms",
            from: "1.1.0"
        )
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "swift-sandbox",
            dependencies: [
                .product(
                    name: "AsyncAlgorithms",
                    package: "swift-async-algorithms"
                )
            ]
        ),
        .testTarget(
            name: "swift-sandboxTests",
            dependencies: ["swift-sandbox"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
