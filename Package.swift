// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ForteCoachKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ForteCoachKit", targets: ["ForteCoachKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ml-explore/mlx-swift-examples.git", from: "2.29.1"),
    ],
    targets: [
        .target(
            name: "ForteCoachKit",
            dependencies: [
                .product(name: "MLXLLM", package: "mlx-swift-examples"),
                .product(name: "MLXLMCommon", package: "mlx-swift-examples"),
            ]
        ),
    ]
)
