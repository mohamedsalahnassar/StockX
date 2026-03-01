//
//  Package.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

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