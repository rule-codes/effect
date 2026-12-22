// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "effect",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Effect", targets: ["Effect"]),
        .library(name: "Effect Dependency", targets: ["Effect Dependency"]),
        .library(name: "Effect Test Support", targets: ["Effect Test Support"]),
    ],
    traits: [
        .trait(name: "Dependency", description: "Effect Dependency: `Effect.perform`, which hands an effect to the handler in the dependency values, and `Effect.Yield`")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/dependency", branch: "main")
    ],
    targets: [
        .target(
            name: "Effect",
            path: "Sources/Effect"
        ),
        .target(
            name: "Effect Dependency",
            dependencies: [
                .target(name: "Effect"),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependency"])),
            ],
            path: "Sources/Effect Dependency"
        ),
        .target(
            name: "Effect Test Support",
            dependencies: [
                .target(name: "Effect")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Effect Tests",
            dependencies: [
                .target(name: "Effect"),
                .target(name: "Effect Test Support"),
            ],
            path: "Tests/Effect Tests"
        ),
        .testTarget(
            name: "Effect Dependency Tests",
            dependencies: [
                .target(name: "Effect"),
                .target(name: "Effect Dependency"),
                .target(name: "Effect Test Support"),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependency"])),
            ],
            path: "Tests/Effect Dependency Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
