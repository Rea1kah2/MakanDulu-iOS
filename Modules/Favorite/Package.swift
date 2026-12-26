// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "FavoriteFeature",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "FavoriteFeature",
            targets: ["FavoriteFeature"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Rea1kah2/MakanDuluCore.git", exact: "1.0.0"),
        .package(path: "../Common"),
        .package(path: "../Restaurant")
    ],
    targets: [
        .target(
            name: "FavoriteFeature",
            dependencies: [
                .product(name: "MakanDuluCore", package: "MakanDuluCore"),
                .product(name: "MakanDuluCommon", package: "Common"),
                .product(name: "RestaurantModule", package: "Restaurant")
            ]
        ),
        .testTarget(
            name: "FavoriteFeatureTests",
            dependencies: ["FavoriteFeature"]
        )
    ]
)
