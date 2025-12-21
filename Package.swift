// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Transmission-Examples",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(name: "ChatTypes", targets: ["ChatTypes"]),
        .executable(name: "ChatServer", targets: ["ChatServer"]),
        .executable(name: "ChatClient", targets: ["ChatClient"]),
    ],
    dependencies: [
        .package(url: "https://github.com/JustinMeans/Transmission.git", branch: "main"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.100.0"),
    ],
    targets: [
        .target(
            name: "ChatTypes",
            dependencies: [
                .product(name: "Transmission", package: "Transmission"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .executableTarget(
            name: "ChatServer",
            dependencies: [
                "ChatTypes",
                .product(name: "Transmission", package: "Transmission"),
                .product(name: "TransmissionVapor", package: "Transmission"),
                .product(name: "Vapor", package: "vapor"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .executableTarget(
            name: "ChatClient",
            dependencies: [
                "ChatTypes",
                .product(name: "Transmission", package: "Transmission"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
