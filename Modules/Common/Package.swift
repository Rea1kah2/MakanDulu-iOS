// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "MakanDuluCommon",
    defaultLocalization: "id",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "MakanDuluCommon",
            targets: ["MakanDuluCommon"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Rea1kah2/MakanDuluCore.git", exact: "1.0.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", exact: "7.9.1")
    ],
    targets: [
        .target(
            name: "MakanDuluCommon",
            dependencies: [
                .product(name: "MakanDuluCore", package: "MakanDuluCore"),
                .product(name: "Kingfisher", package: "Kingfisher")
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "MakanDuluCommonTests",
            dependencies: ["MakanDuluCommon"]
        )
    ]
)
