// swift-tools-version:5.9
//
// MacBridge – Paketdefinition (Swift Package Manager)
//
// Aufbau:
//   MacBridgeCore   plattformunabhängige Logik (baut auf macOS und Linux)
//   MacBridgeMacOS  macOS-spezifische Systemabfragen (sysctl, Metal)
//   macbridge       Kommandozeilenprogramm (z. B. "macbridge doctor")
//
// Es gibt bewusst keine externen Abhängigkeiten.

import PackageDescription

let package = Package(
    name: "MacBridge",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "MacBridgeCore", targets: ["MacBridgeCore"]),
        .library(name: "MacBridgeMacOS", targets: ["MacBridgeMacOS"]),
        .executable(name: "macbridge", targets: ["macbridge"])
    ],
    targets: [
        // Plattformunabhängig: nur Swift-Standardbibliothek und Foundation.
        .target(name: "MacBridgeCore"),

        // macOS-spezifisch. Auf anderen Plattformen enthält das Modul nur
        // eine kleine Platzhalter-Deklaration und wird nicht verwendet.
        .target(
            name: "MacBridgeMacOS",
            dependencies: ["MacBridgeCore"]
        ),

        // Kommandozeilenprogramm.
        .executableTarget(
            name: "macbridge",
            dependencies: [
                "MacBridgeCore",
                .target(name: "MacBridgeMacOS", condition: .when(platforms: [.macOS]))
            ]
        ),

        // Tests. Die macOS-Tests sind in der Testdatei mit #if os(macOS) geschützt.
        .testTarget(
            name: "MacBridgeCoreTests",
            dependencies: [
                "MacBridgeCore",
                .target(name: "MacBridgeMacOS", condition: .when(platforms: [.macOS]))
            ]
        )
    ]
)
