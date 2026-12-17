// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CozyKit",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "CozyKit", targets: ["CozyKit"]),
        .library(name: "CozyKitTemplates", targets: ["CozyKitTemplates"]),
        .library(name: "CozyKitGallery", targets: ["CozyKitGallery"])
    ],
    targets: [
        .target(name: "CozyKit"),
        .target(name: "CozyKitTemplates", dependencies: ["CozyKit"]),
        .target(name: "CozyKitGallery", dependencies: ["CozyKit", "CozyKitTemplates"]),
        .testTarget(name: "CozyKitTests", dependencies: ["CozyKit", "CozyKitTemplates"])
    ]
)
