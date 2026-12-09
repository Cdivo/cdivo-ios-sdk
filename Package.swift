// swift-tools-version: 6.0
// CdivoSDK — CDIVO identity verification for iOS.
// Add this package in Xcode (File → Add Package Dependencies…) with the URL
// https://github.com/Cdivo/cdivo-ios-sdk and link the CdivoSDK library to your app.

import PackageDescription

let package = Package(
    name: "CdivoSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "CdivoSDK", targets: ["CdivoSDK"]),
    ],
    targets: [
        .binaryTarget(
            name: "CdivoSDK",
            url: "https://github.com/Cdivo/cdivo-ios-sdk/releases/download/0.1.0/CdivoSDK.xcframework.zip",
            checksum: "8ae8a38c75c09889edb5ff2b1de3c5407c6df06d5c578e34ec0ba4e34cfafb2e"
        ),
    ]
)
