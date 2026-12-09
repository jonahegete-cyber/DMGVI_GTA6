// MacSystemProbe.swift
//
// macOS-spezifische Systemabfragen: Hardware-Architektur, Rosetta 2,
// Prozessor-Modell und Metal-Geräte. Alles, was Apple-Systemaufrufe
// benötigt, steht ausschließlich in dieser Datei.
//
// WICHTIG: Dieser Code wurde ohne Zugriff auf einen Mac geschrieben und ist
// bisher NICHT auf echter Mac-Hardware verifiziert. Siehe README, Abschnitt "Teststatus".
//
// Verwendete (dokumentierte) Schnittstellen:
//  - sysctlbyname (Darwin): "hw.optional.arm64", "hw.machine", "hw.physicalcpu",
//    "hw.logicalcpu", "machdep.cpu.brand_string", "sysctl.proc_translated"
//  - Metal: MTLCopyAllDevices(), MTLDevice.name / isLowPower / isHeadless /
//    hasUnifiedMemory / recommendedMaxWorkingSetSize / supportsFamily(_:)

#if os(macOS)

import Darwin
import Foundation
import Metal
import MacBridgeCore

public struct MacSystemProbe: SystemProbe {
    private let portable = PortableSystemProbe()

    public init() {}

    // MARK: - Von der portablen Abfrage übernommen

    public func operatingSystem() -> ProbeValue<OperatingSystemInfo> {
        return portable.operatingSystem()
    }

    public func physicalMemoryBytes() -> ProbeValue<UInt64> {
        return portable.physicalMemoryBytes()
    }

    public func freeDiskBytes() -> ProbeValue<UInt64> {
        return portable.freeDiskBytes()
    }

    // MARK: - macOS-spezifisch

    public func processTranslation() -> ProbeValue<ProcessTranslation> {
        // "sysctl.proc_translated" ist 1, wenn der Prozess von Rosetta 2 übersetzt wird,
        // und 0, wenn er nativ läuft. Auf Intel-Macs und sehr alten macOS-Versionen
        // existiert der Eintrag nicht.
        guard let value = SysctlReader.integer("sysctl.proc_translated", as: Int32.self) else {
            return .fail(.readFailed, "sysctl.proc_translated nicht lesbar (auf Intel-Macs erwartbar)")
        }
        let state: ProcessTranslation = (value == 1) ? .translatedByRosetta : .native
        return .known(state)
    }

    public func hardwareArchitecture() -> ProbeValue<CPUArchitecture> {
        // 1. Läuft das Programm unter Rosetta 2, ist die Hardware zwingend Apple Silicon.
        if SysctlReader.integer("sysctl.proc_translated", as: Int32.self) == 1 {
            return .known(.arm64)
        }
        // 2. "hw.optional.arm64" ist 1 auf Apple Silicon.
        if SysctlReader.integer("hw.optional.arm64", as: Int32.self) == 1 {
            return .known(.arm64)
        }
        // 3. Sonst den Maschinennamen auswerten (auf Intel-Macs "x86_64").
        if let machine = SysctlReader.string("hw.machine") {
            return .known(CPUArchitecture.parse(machine: machine))
        }
        return .fail(.readFailed, "hw.optional.arm64 und hw.machine nicht lesbar")
    }

    public func cpu() -> ProbeValue<CPUInfo> {
        let model = SysctlReader.string("machdep.cpu.brand_string")
        let physical = SysctlReader.integer("hw.physicalcpu", as: Int32.self).map { Int($0) }
        let logical = SysctlReader.integer("hw.logicalcpu", as: Int32.self).map { Int($0) }
        if model == nil && physical == nil && logical == nil {
            return .fail(.readFailed, "Prozessor-Werte per sysctl nicht lesbar")
        }
        return .known(CPUInfo(model: model, physicalCores: physical, logicalCores: logical))
    }

    public func metal() -> ProbeValue<MetalInfo> {
        let devices = MTLCopyAllDevices()
        if devices.isEmpty {
            return .fail(.metalUnavailable, "Metal meldet keine Grafikgeräte (z. B. in manchen virtuellen Maschinen)")
        }
        return .known(MetalInfo(devices: devices.map { MacSystemProbe.describe($0) }))
    }

    private static func describe(_ device: MTLDevice) -> MetalDeviceInfo {
        // Ausgewählte GPU-Familien. supportsFamily liefert nur ja/nein; "nein" bedeutet
        // hier "von Metal nicht gemeldet".
        let candidates: [(String, MTLGPUFamily)] = [
            ("apple7", .apple7),
            ("apple8", .apple8),
            ("mac2", .mac2),
            ("metal3", .metal3)
        ]
        var families: [String] = []
        for (label, family) in candidates where device.supportsFamily(family) {
            families.append(label)
        }
        return MetalDeviceInfo(
            name: device.name,
            isLowPower: device.isLowPower,
            isHeadless: device.isHeadless,
            hasUnifiedMemory: device.hasUnifiedMemory,
            recommendedMaxWorkingSetBytes: device.recommendedMaxWorkingSetSize,
            supportedFamilies: families
        )
    }
}

/// Dünne Hilfsschicht um sysctlbyname.
enum SysctlReader {
    static func string(_ name: String) -> String? {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else {
            return nil
        }
        var buffer = [UInt8](repeating: 0, count: size)
        guard sysctlbyname(name, &buffer, &size, nil, 0) == 0 else {
            return nil
        }
        let bytes = buffer.prefix(while: { $0 != 0 })
        let text = String(decoding: bytes, as: UTF8.self)
        return text.isEmpty ? nil : text
    }

    static func integer<T: FixedWidthInteger>(_ name: String, as type: T.Type) -> T? {
        var value: T = 0
        var size = MemoryLayout<T>.size
        guard sysctlbyname(name, &value, &size, nil, 0) == 0 else {
            return nil
        }
        return value
    }
}

#endif
