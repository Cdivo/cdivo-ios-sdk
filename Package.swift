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
            url: "https://github.com/Cdivo/cdivo-ios-sdk/releases/download/0.1.1/CdivoSDK.xcframework.zip",
            checksum: "d1bd7cb8823d74fe7eec38f603f8862ee743b2aaf4a9e743020a664b94d97ff9"
        ),
    ]
)
