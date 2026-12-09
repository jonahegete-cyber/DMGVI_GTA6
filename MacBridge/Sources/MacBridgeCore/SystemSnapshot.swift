// SystemSnapshot.swift
//
// Momentaufnahme aller Systemwerte. Wird mit `SystemSnapshot.collect`
// aus einem `SystemProbe` erzeugt und von `DiagnosticReport` formatiert.

public struct SystemSnapshot: Equatable {
    public let operatingSystem: ProbeValue<OperatingSystemInfo>
    /// Architektur, für die dieses Programm kompiliert wurde (immer bekannt).
    public let buildArchitecture: CPUArchitecture
    public let hardwareArchitecture: ProbeValue<CPUArchitecture>
    public let processTranslation: ProbeValue<ProcessTranslation>
    public let cpu: ProbeValue<CPUInfo>
    public let physicalMemoryBytes: ProbeValue<UInt64>
    public let freeDiskBytes: ProbeValue<UInt64>
    public let metal: ProbeValue<MetalInfo>

    public init(
        operatingSystem: ProbeValue<OperatingSystemInfo>,
        buildArchitecture: CPUArchitecture,
        hardwareArchitecture: ProbeValue<CPUArchitecture>,
        processTranslation: ProbeValue<ProcessTranslation>,
        cpu: ProbeValue<CPUInfo>,
        physicalMemoryBytes: ProbeValue<UInt64>,
        freeDiskBytes: ProbeValue<UInt64>,
        metal: ProbeValue<MetalInfo>
    ) {
        self.operatingSystem = operatingSystem
        self.buildArchitecture = buildArchitecture
        self.hardwareArchitecture = hardwareArchitecture
        self.processTranslation = processTranslation
        self.cpu = cpu
        self.physicalMemoryBytes = physicalMemoryBytes
        self.freeDiskBytes = freeDiskBytes
        self.metal = metal
    }

    /// Fragt alle Werte beim übergebenen Probe ab.
    public static func collect(using probe: SystemProbe) -> SystemSnapshot {
        return SystemSnapshot(
            operatingSystem: probe.operatingSystem(),
            buildArchitecture: CPUArchitecture.compiledFor,
            hardwareArchitecture: probe.hardwareArchitecture(),
            processTranslation: probe.processTranslation(),
            cpu: probe.cpu(),
            physicalMemoryBytes: probe.physicalMemoryBytes(),
            freeDiskBytes: probe.freeDiskBytes(),
            metal: probe.metal()
        )
    }
}
