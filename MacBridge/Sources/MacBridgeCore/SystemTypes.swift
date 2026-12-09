// SystemTypes.swift
//
// Einfache Datentypen für die Systemdiagnose. Alle Typen sind
// plattformunabhängig, damit sie auch auf Linux-CI-Runnern getestet werden können.

import Foundation

/// Betriebssystem mit Name und Version.
public struct OperatingSystemInfo: Equatable, Sendable {
    public let name: String
    public let version: String

    public init(name: String, version: String) {
        self.name = name
        self.version = version
    }
}

/// CPU-Architektur.
public enum CPUArchitecture: Equatable, Sendable {
    case arm64
    case x86_64
    /// Eine andere, von MacBridge nicht ausgewertete Architektur (Originaltext).
    case other(String)

    /// Wandelt einen Maschinennamen (z. B. aus `uname -m`) in eine Architektur um.
    public static func parse(machine: String) -> CPUArchitecture {
        let normalized = machine.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch normalized {
        case "arm64", "aarch64", "arm64e":
            return .arm64
        case "x86_64", "amd64":
            return .x86_64
        default:
            return .other(machine)
        }
    }

    /// Architektur, für die dieses Programm kompiliert wurde.
    /// Das ist NICHT zwingend die Hardware-Architektur (Rosetta 2!).
    public static var compiledFor: CPUArchitecture {
        #if arch(arm64)
        return .arm64
        #elseif arch(x86_64)
        return .x86_64
        #else
        return .other("unbekannt")
        #endif
    }

    /// Anzeigetext für Berichte.
    public var displayName: String {
        switch self {
        case .arm64:
            return "arm64 (ARM64)"
        case .x86_64:
            return "x86_64 (Intel/AMD)"
        case .other(let raw):
            return "\(raw) (nicht ausgewertet)"
        }
    }
}

/// Ob das laufende Programm von Rosetta 2 übersetzt wird.
public enum ProcessTranslation: Equatable, Sendable {
    case native
    case translatedByRosetta

    public var displayName: String {
        switch self {
        case .native:
            return "nein (Programm läuft nativ)"
        case .translatedByRosetta:
            return "ja (Programm läuft unter Rosetta 2)"
        }
    }
}

/// Informationen zum Prozessor. Einzelne Felder können unbekannt (nil) sein.
public struct CPUInfo: Equatable, Sendable {
    public let model: String?
    public let physicalCores: Int?
    public let logicalCores: Int?

    public init(model: String?, physicalCores: Int?, logicalCores: Int?) {
        self.model = model
        self.physicalCores = physicalCores
        self.logicalCores = logicalCores
    }
}

/// Ein von Metal gemeldetes Grafikgerät.
public struct MetalDeviceInfo: Equatable, Sendable {
    public let name: String
    public let isLowPower: Bool
    public let isHeadless: Bool
    public let hasUnifiedMemory: Bool
    /// Von Metal empfohlene maximale Arbeitsmenge in Bytes (nil = unbekannt).
    public let recommendedMaxWorkingSetBytes: UInt64?
    /// Namen der von Metal gemeldeten und von MacBridge geprüften GPU-Familien.
    public let supportedFamilies: [String]

    public init(
        name: String,
        isLowPower: Bool,
        isHeadless: Bool,
        hasUnifiedMemory: Bool,
        recommendedMaxWorkingSetBytes: UInt64?,
        supportedFamilies: [String]
    ) {
        self.name = name
        self.isLowPower = isLowPower
        self.isHeadless = isHeadless
        self.hasUnifiedMemory = hasUnifiedMemory
        self.recommendedMaxWorkingSetBytes = recommendedMaxWorkingSetBytes
        self.supportedFamilies = supportedFamilies
    }
}

/// Ergebnis der Metal-Abfrage.
public struct MetalInfo: Equatable, Sendable {
    public let devices: [MetalDeviceInfo]

    public init(devices: [MetalDeviceInfo]) {
        self.devices = devices
    }
}
