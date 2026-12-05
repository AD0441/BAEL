// swift-tools-version: 6.2
import PackageDescription
let package = Package(
    name: "BAEL", defaultLocalization: "es", platforms: [.macOS(.v14)],
    products: [.executable(name: "Bael", targets: ["BaelApp"]), .executable(name: "BaelBench", targets: ["BaelBench"])],
    dependencies: [.package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.20")],
    targets: [
        .target(name: "BaelCore", resources: [.process("Resources")]),
        .target(name: "BaelFormats", dependencies: ["BaelCore", .product(name: "ZIPFoundation", package: "ZIPFoundation")]),
        .executableTarget(name: "BaelApp", dependencies: ["BaelCore", "BaelFormats"], swiftSettings: [.defaultIsolation(MainActor.self), .enableUpcomingFeature("NonisolatedNonsendingByDefault")]),
        .executableTarget(name: "BaelBench", dependencies: ["BaelCore", "BaelFormats"]),
        .testTarget(name: "BaelTests", dependencies: ["BaelCore", "BaelFormats", "BaelApp", .product(name: "ZIPFoundation", package: "ZIPFoundation")], resources: [.copy("Fixtures")])
    ], swiftLanguageModes: [.v6]
)
