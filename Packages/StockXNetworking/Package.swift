// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "StockXNetworking",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "StockXNetworking",
            targets: ["StockXNetworking"]
        ),
    ],
    dependencies: [
        .package(path: "../StockXCore"),
    ],
    targets: [
        .target(
            name: "StockXNetworking",
            dependencies: ["StockXCore"]
        ),
        .testTarget(
            name: "StockXNetworkingTests",
            dependencies: ["StockXNetworking"]
        ),
    ]
)
