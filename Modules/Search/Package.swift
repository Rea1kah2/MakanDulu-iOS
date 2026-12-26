// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "SearchFeature",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "SearchFeature",
            targets: ["SearchFeature"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Rea1kah2/MakanDuluCore.git", exact: "1.0.0"),
        .package(path: "../Common"),
        .package(path: "../Restaurant")
    ],
    targets: [
        .target(
            name: "SearchFeature",
            dependencies: [
                .product(name: "MakanDuluCore", package: "MakanDuluCore"),
                .product(name: "MakanDuluCommon", package: "Common"),
                .product(name: "RestaurantModule", package: "Restaurant")
            ]
        ),
        .testTarget(
            name: "SearchFeatureTests",
            dependencies: ["SearchFeature"]
        )
    ]
)
