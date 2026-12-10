// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FinancialNewsCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "FinancialNewsCore", path: "FinancialNews",
                exclude: ["App", "Assets.xcassets", "Components", "Features"]),
        .testTarget(name: "FinancialNewsTests", dependencies: ["FinancialNewsCore"],
                    path: "Tests/FinancialNewsTests")
    ]
)
