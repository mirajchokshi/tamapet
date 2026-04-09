// swift-tools-version: 5.9
// NOTE: This Package.swift documents the project structure and shared code.
// The actual iOS app and widget require an Xcode project with proper targets.
// Use this to understand the code organization and build the shared module.

import PackageDescription

let package = Package(
    name: "TamaPet",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "TamaPetShared", targets: ["TamaPetShared"]),
    ],
    targets: [
        .target(
            name: "TamaPetShared",
            path: "Shared"
        ),
    ]
)
