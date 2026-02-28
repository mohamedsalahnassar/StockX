// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "StockXCore",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "StockXCore",
            targets: ["StockXCore"]
        ),
    ],
    targets: [
        .target(
            name: "StockXCore"
        ),
        .testTarget(
            name: "StockXCoreTests",
            dependencies: ["StockXCore"]
        ),
    ]
)
