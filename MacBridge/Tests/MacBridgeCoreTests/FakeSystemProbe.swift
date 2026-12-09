// FakeSystemProbe.swift
//
// Test-Attrappe für SystemProbe. Liefert feste, frei einstellbare Werte,
// damit Bericht und Befehle ohne echtes System geprüft werden können.

import MacBridgeCore

struct FakeSystemProbe: SystemProbe {
    var os: ProbeValue<OperatingSystemInfo> = .known(OperatingSystemInfo(name: "macOS", version: "14.5.0"))
    var hardwareArch: ProbeValue<CPUArchitecture> = .known(.arm64)
    var translation: ProbeValue<ProcessTranslation> = .known(.native)
    var cpuInfo: ProbeValue<CPUInfo> = .known(CPUInfo(model: "Apple M2 Pro", physicalCores: 10, logicalCores: 10))
    /// 16 GiB
    var memory: ProbeValue<UInt64> = .known(17_179_869_184)
    /// 100 GiB
    var disk: ProbeValue<UInt64> = .known(107_374_182_400)
    var metalInfo: ProbeValue<MetalInfo> = .known(
        MetalInfo(devices: [
            MetalDeviceInfo(
                name: "Apple M2 Pro",
                isLowPower: false,
                isHeadless: false,
                hasUnifiedMemory: true,
                recommendedMaxWorkingSetBytes: 12_884_901_888, // 12 GiB
                supportedFamilies: ["apple7", "apple8", "metal3"]
            )
        ])
    )

    /// Eine Attrappe, bei der alles "nicht verfügbar" ist.
    static func allUnavailable() -> FakeSystemProbe {
        var probe = FakeSystemProbe()
        probe.os = .fail(.unsupportedPlatform, "Test")
        probe.hardwareArch = .fail(.unsupportedPlatform, "Test")
        probe.translation = .fail(.unsupportedPlatform, "Test")
        probe.cpuInfo = .fail(.unsupportedPlatform, "Test")
        probe.memory = .fail(.unsupportedPlatform, "Test")
        probe.disk = .fail(.unsupportedPlatform, "Test")
        probe.metalInfo = .fail(.unsupportedPlatform, "Test")
        return probe
    }

    func operatingSystem() -> ProbeValue<OperatingSystemInfo> { return os }
    func hardwareArchitecture() -> ProbeValue<CPUArchitecture> { return hardwareArch }
    func processTranslation() -> ProbeValue<ProcessTranslation> { return translation }
    func cpu() -> ProbeValue<CPUInfo> { return cpuInfo }
    func physicalMemoryBytes() -> ProbeValue<UInt64> { return memory }
    func freeDiskBytes() -> ProbeValue<UInt64> { return disk }
    func metal() -> ProbeValue<MetalInfo> { return metalInfo }
}
