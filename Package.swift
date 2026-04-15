// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "EEnumMacro",
    platforms: [.macOS(.v13), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13)],
    products: [
        .library(
            name: "EEnumMacro",
            targets: ["EEnumMacro"]
        ),
        .executable(
            name: "EEnumMacroClient",
            targets: ["EEnumMacroClient"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "603.0.0-latest")
    ],
    targets: [
        .macro(
            name: "EEnumMacroMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),

        .target(name: "EEnumMacro", dependencies: ["EEnumMacroMacros"]),

        .executableTarget(name: "EEnumMacroClient", dependencies: ["EEnumMacro"]),

        .testTarget(
            name: "EEnumMacroTests",
            dependencies: [
                "EEnumMacroMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
