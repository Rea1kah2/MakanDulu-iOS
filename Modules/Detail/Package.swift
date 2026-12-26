// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "DetailFeature",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "DetailFeature",
            targets: ["DetailFeature"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Rea1kah2/MakanDuluCore.git", exact: "1.0.0"),
        .package(path: "../Common"),
        .package(path: "../Restaurant")
    ],
    targets: [
        .target(
            name: "DetailFeature",
            dependencies: [
                .product(name: "MakanDuluCore", package: "MakanDuluCore"),
                .product(name: "MakanDuluCommon", package: "Common"),
                .product(name: "RestaurantModule", package: "Restaurant")
            ]
        ),
        .testTarget(
            name: "DetailFeatureTests",
            dependencies: ["DetailFeature"]
        )
    ]
)
