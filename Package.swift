// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwiftContentLayout",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "SwiftContentLayout", targets: ["SwiftContentLayout"]),
    ],
    targets: [
        // SwiftUI layouts for content in text: small tables (column widths by content, rows,
        // and rules or other views spanning the table), pictures by name through resolvers the
        // client chains, and measuring text on one line.
        .target(name: "SwiftContentLayout"),
        .testTarget(
            name: "SwiftContentLayoutTests",
            dependencies: ["SwiftContentLayout"]
        ),
    ]
)
