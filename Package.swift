// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WeatherWidget",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "WeatherWidget",
            path: "Sources/WeatherWidget"
        )
    ]
)
