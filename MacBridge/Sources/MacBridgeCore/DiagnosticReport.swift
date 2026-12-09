// DiagnosticReport.swift
//
// Formatiert einen SystemSnapshot als lesbaren Textbericht (deutsch).
// Regeln:
//  - Nicht ermittelte Werte werden als "unbekannt" mit Grund ausgegeben.
//  - Nicht geprüfte Funktionen (Vulkan, Wine, ...) werden ausdrücklich als
//    "nicht geprüft" aufgeführt und nie als unterstützt dargestellt.
//  - Der Bericht enthält keine Benutzernamen, Hostnamen oder Pfade.

import Foundation

public enum DiagnosticReport {
    public static let unknownText = "unbekannt"

    private static let labelWidth = 32

    public static func render(
        _ snapshot: SystemSnapshot,
        version: String = MacBridgeVersion.current,
        generatedAt: Date? = nil,
        redactor: Redactor = Redactor()
    ) -> String {
        var lines: [String] = []

        lines.append("MacBridge Diagnosebericht")
        lines.append("=========================")
        lines.append(row("MacBridge-Version", "\(version) (Pre-Alpha)"))
        if let generatedAt = generatedAt {
            lines.append(row("Erstellt (UTC)", isoString(generatedAt)))
        }

        lines.append("")
        lines.append("[System]")
        lines.append(row("Betriebssystem", describe(snapshot.operatingSystem) { "\($0.name) \($0.version)" }))
        lines.append(row("Hardware-Architektur", describe(snapshot.hardwareArchitecture) { $0.displayName }))
        lines.append(row("Programm kompiliert für", snapshot.buildArchitecture.displayName))
        lines.append(row("Prozessübersetzung (Rosetta 2)", describe(snapshot.processTranslation) { $0.displayName }))

        lines.append("")
        lines.append("[Prozessor]")
        switch snapshot.cpu {
        case .known(let cpu):
            lines.append(row("Modell", cpu.model ?? unknownText))
            lines.append(row("Kerne (physisch)", cpu.physicalCores.map { String($0) } ?? unknownText))
            lines.append(row("Kerne (logisch)", cpu.logicalCores.map { String($0) } ?? unknownText))
        case .unavailable(let reason):
            lines.append(row("Modell", "\(unknownText) (\(reason))"))
            lines.append(row("Kerne (physisch)", unknownText))
            lines.append(row("Kerne (logisch)", unknownText))
        }

        lines.append("")
        lines.append("[Speicher]")
        lines.append(row("Installierter Arbeitsspeicher", describe(snapshot.physicalMemoryBytes) { ByteFormatter.format($0) }))
        lines.append(row("Freier Arbeitsspeicher", "nicht gemessen (Wert schwankt stark)"))
        lines.append(row("Freier Speicherplatz (Home)", describe(snapshot.freeDiskBytes) { ByteFormatter.format($0) }))

        lines.append("")
        lines.append("[Grafik und Metal]")
        switch snapshot.metal {
        case .known(let info):
            lines.append(row("Metal-Geräte (Anzahl)", String(info.devices.count)))
            for (index, device) in info.devices.enumerated() {
                lines.append("  Gerät \(index + 1): \(device.name)")
                lines.append(row("Energiesparend (isLowPower)", yesNo(device.isLowPower), indent: 4))
                lines.append(row("Ohne Display (isHeadless)", yesNo(device.isHeadless), indent: 4))
                lines.append(row("Einheitlicher Speicher", yesNo(device.hasUnifiedMemory), indent: 4))
                let workingSet = device.recommendedMaxWorkingSetBytes.map { ByteFormatter.format($0) } ?? unknownText
                lines.append(row("Empfohlenes GPU-Arbeitsset", workingSet, indent: 4))
                let families = device.supportedFamilies.isEmpty
                    ? "keine der geprüften Familien gemeldet"
                    : device.supportedFamilies.joined(separator: ", ")
                lines.append(row("GPU-Familien (geprüfte Auswahl)", families, indent: 4))
            }
            lines.append("  Hinweis: GPU-Daten stammen ausschließlich aus der Metal-Abfrage.")
        case .unavailable(let reason):
            lines.append(row("Metal", "\(unknownText) (\(reason))"))
        }

        lines.append("")
        lines.append("[Nicht geprüft]")
        lines.append(row("Vulkan / MoltenVK / KosmicKrisp", "nicht geprüft (geplant: Phase 4)"))
        lines.append(row("DirectX-Kompatibilität", "nicht geprüft (geplant: Phase 4)"))
        lines.append(row("Wine", "nicht geprüft (geplant: Phase 3)"))

        lines.append("")
        lines.append("Hinweise:")
        lines.append("- \"\(unknownText)\" heißt: nicht ermittelt. Das bedeutet NICHT \"nicht unterstützt\".")
        lines.append("- Der Bericht wird nur lokal ausgegeben und nicht übertragen.")
        lines.append("- Der Bericht fragt keine Benutzernamen, Hostnamen oder Pfade ab;")
        lines.append("  bekannte Benutzerdaten werden zusätzlich entfernt.")
        lines.append("- MacBridge startet in dieser Version keine Windows-Programme.")

        return redactor.redact(lines.joined(separator: "\n"))
    }

    // MARK: - Hilfsfunktionen

    private static func row(_ label: String, _ value: String, indent: Int = 0) -> String {
        let prefix = String(repeating: " ", count: indent)
        let padding = String(repeating: " ", count: max(0, labelWidth - label.count))
        return "\(prefix)\(label)\(padding) : \(value)"
    }

    private static func describe<T>(_ value: ProbeValue<T>, _ format: (T) -> String) -> String {
        switch value {
        case .known(let known):
            return format(known)
        case .unavailable(let reason):
            return "\(unknownText) (\(reason))"
        }
    }

    private static func yesNo(_ flag: Bool) -> String {
        return flag ? "ja" : "nein"
    }

    private static func isoString(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
}
