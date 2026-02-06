// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "LockInFeature",
    platforms: [.iOS(.v17)],
    products: [
        .library(
            name: "LockInFeature",
            targets: ["LockInFeature"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "LockInFeature",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
            ]
        ),
        .testTarget(
            name: "LockInFeatureTests",
            dependencies: [
                "LockInFeature",
            ]
        ),
    ]
)
