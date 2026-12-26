// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "RestaurantModule",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "RestaurantModule",
            targets: ["RestaurantModule"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Rea1kah2/MakanDuluCore.git", exact: "1.0.0"),
        .package(url: "https://github.com/Alamofire/Alamofire.git", exact: "5.6.4")
    ],
    targets: [
        .target(
            name: "RestaurantModule",
            dependencies: [
                .product(name: "MakanDuluCore", package: "MakanDuluCore"),
                .product(name: "Alamofire", package: "Alamofire")
            ]
        ),
        .testTarget(
            name: "RestaurantModuleTests",
            dependencies: ["RestaurantModule"]
        )
    ]
)
