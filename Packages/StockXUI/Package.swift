// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "StockXUI",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "StockXUI",
            targets: ["StockXUI"]
        ),
    ],
    dependencies: [
        .package(path: "../StockXCore"),
    ],
    targets: [
        .target(
            name: "StockXUI",
            dependencies: ["StockXCore"]
        ),
        .testTarget(
            name: "StockXUITests",
            dependencies: ["StockXUI"]
        ),
    ]
)