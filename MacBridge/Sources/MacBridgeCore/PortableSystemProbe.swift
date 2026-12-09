// PortableSystemProbe.swift
//
// Plattformunabhängige Systemabfragen, die nur Foundation benötigen.
// Läuft auf macOS und Linux. Alles, was macOS-spezifisch ist
// (Hardware-Architektur, Prozessor-Modell, Rosetta, Metal), meldet
// dieser Probe ausdrücklich als "nicht verfügbar".
// Die macOS-Abfragen stehen im Modul MacBridgeMacOS.

import Foundation

public struct PortableSystemProbe: SystemProbe {
    public init() {}

    public func operatingSystem() -> ProbeValue<OperatingSystemInfo> {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let versionText = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        let name: String
        #if os(macOS)
        name = "macOS"
        #elseif os(Linux)
        name = "Linux"
        #else
        name = "unbekanntes Betriebssystem"
        #endif
        return .known(OperatingSystemInfo(name: name, version: versionText))
    }

    public func hardwareArchitecture() -> ProbeValue<CPUArchitecture> {
        return .fail(.unsupportedPlatform, "Hardware-Architektur wird nur von der macOS-Abfrage ermittelt")
    }

    public func processTranslation() -> ProbeValue<ProcessTranslation> {
        return .fail(.unsupportedPlatform, "Rosetta-Erkennung wird nur von der macOS-Abfrage durchgeführt")
    }

    public func cpu() -> ProbeValue<CPUInfo> {
        return .fail(.unsupportedPlatform, "Prozessor-Details werden nur von der macOS-Abfrage ermittelt")
    }

    public func physicalMemoryBytes() -> ProbeValue<UInt64> {
        let bytes = ProcessInfo.processInfo.physicalMemory
        if bytes == 0 {
            return .fail(.readFailed, "Das System meldet 0 Bytes Arbeitsspeicher")
        }
        return .known(bytes)
    }

    public func freeDiskBytes() -> ProbeValue<UInt64> {
        do {
            // Es wird das Volume des Home-Verzeichnisses abgefragt. Der Pfad selbst
            // wird nicht in den Bericht übernommen.
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            if let number = attributes[.systemFreeSize] as? NSNumber {
                return .known(number.uint64Value)
            }
            if let value = attributes[.systemFreeSize] as? UInt64 {
                return .known(value)
            }
            return .fail(.readFailed, "Das Dateisystem meldet keinen Wert für freien Speicherplatz")
        } catch {
            return .fail(.readFailed, "Abfrage des Dateisystems fehlgeschlagen")
        }
    }

    public func metal() -> ProbeValue<MetalInfo> {
        return .fail(.unsupportedPlatform, "Metal gibt es nur auf Apple-Plattformen")
    }
}
