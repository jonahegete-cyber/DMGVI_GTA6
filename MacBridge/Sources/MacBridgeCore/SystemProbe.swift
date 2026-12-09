// SystemProbe.swift
//
// Schnittstelle für Systemabfragen. Die plattformunabhängige Logik
// (Bericht, Befehle) kennt nur dieses Protokoll. Dadurch lassen sich
// macOS-spezifische Abfragen (MacBridgeMacOS) von der Logik trennen und
// die Logik mit einer Test-Attrappe prüfen.

public protocol SystemProbe {
    /// Betriebssystem und Version.
    func operatingSystem() -> ProbeValue<OperatingSystemInfo>
    /// Architektur der Hardware (nicht die des Programms).
    func hardwareArchitecture() -> ProbeValue<CPUArchitecture>
    /// Ob dieses Programm gerade von Rosetta 2 übersetzt wird.
    func processTranslation() -> ProbeValue<ProcessTranslation>
    /// Prozessor-Informationen.
    func cpu() -> ProbeValue<CPUInfo>
    /// Installierter Arbeitsspeicher in Bytes.
    func physicalMemoryBytes() -> ProbeValue<UInt64>
    /// Freier Speicherplatz auf dem Volume des Home-Verzeichnisses in Bytes.
    func freeDiskBytes() -> ProbeValue<UInt64>
    /// Metal-Grafikgeräte.
    func metal() -> ProbeValue<MetalInfo>
}
