// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "document_detection",
    defaultLocalization: "en",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "document-detection", targets: ["document_detection"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "document_detection",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("Resources"),
                .process("PrivacyInfo.xcprivacy"),
            ]
        )
    ]
)
