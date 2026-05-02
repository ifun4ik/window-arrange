// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WindowArrange",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "window-arrange", targets: ["WindowArrange"]),
        .executable(name: "window-arrange-ui", targets: ["WindowArrangeUI"])
    ],
    targets: [
        .target(name: "WindowArrangeCore"),
        .executableTarget(name: "WindowArrange", dependencies: ["WindowArrangeCore"]),
        .executableTarget(
            name: "WindowArrangeUI",
            dependencies: ["WindowArrangeCore"],
            resources: [.process("Resources")]
        )
    ]
)
