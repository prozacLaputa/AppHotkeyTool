// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AppHotkeyTool",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "AppHotkeyCore", targets: ["AppHotkeyCore"]),
        .executable(name: "AppHotkeyTool", targets: ["AppHotkeyTool"])
    ],
    targets: [
        .target(name: "AppHotkeyCore"),
        .executableTarget(
            name: "AppHotkeyTool",
            dependencies: ["AppHotkeyCore"]
        ),
        .testTarget(
            name: "AppHotkeyCoreTests",
            dependencies: ["AppHotkeyCore"]
        )
    ]
)
