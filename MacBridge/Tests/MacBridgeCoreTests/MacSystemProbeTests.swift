// MacSystemProbeTests.swift
//
// Tests für die echten macOS-Systemabfragen. Sie laufen NUR auf macOS
// (lokal oder auf einem GitHub-macOS-Runner) und sind auf Linux leer.
//
// HINWEIS: Diese Tests prüfen reale Systemwerte. Ein grüner Lauf auf einem
// GitHub-Runner beweist nur, dass die Abfragen dort Werte liefern. Ob die Werte
// auf einem echten Mac mit realer GPU stimmen, muss ein Mensch prüfen.

#if os(macOS)

import XCTest
import MacBridgeCore
import MacBridgeMacOS

final class MacSystemProbeTests: XCTestCase {
    private let probe = MacSystemProbe()

    func testModuleReportsAvailability() {
        XCTAssertTrue(MacBridgeMacOSModule.isAvailable)
    }

    func testOperatingSystemIsMacOS() {
        let result = probe.operatingSystem()
        XCTAssertEqual(result.valueIfKnown?.name, "macOS")
    }

    func testHardwareArchitectureIsKnown() {
        let result = probe.hardwareArchitecture()
        guard let architecture = result.valueIfKnown else {
            XCTFail("Hardware-Architektur nicht ermittelt: \(result)")
            return
        }
        XCTAssertTrue(architecture == .arm64 || architecture == .x86_64, "Unerwartet: \(architecture)")
    }

    func testRosettaImpliesAppleSilicon() {
        // Wird das Programm von Rosetta übersetzt, muss die Hardware arm64 sein.
        if probe.processTranslation().valueIfKnown == .translatedByRosetta {
            XCTAssertEqual(probe.hardwareArchitecture().valueIfKnown, .arm64)
        }
    }

    func testCPUInfoIsKnownAndHasCores() {
        let result = probe.cpu()
        guard let info = result.valueIfKnown else {
            XCTFail("Prozessor nicht ermittelt: \(result)")
            return
        }
        XCTAssertGreaterThan(info.logicalCores ?? 0, 0)
    }

    func testMemoryIsPositive() {
        XCTAssertGreaterThan(probe.physicalMemoryBytes().valueIfKnown ?? 0, 0)
    }

    func testMetalResultIsConsistent() {
        // Auf virtuellen Maschinen kann Metal fehlen. Dann muss das ausdrücklich gemeldet werden.
        switch probe.metal() {
        case .known(let info):
            XCTAssertFalse(info.devices.isEmpty)
            for device in info.devices {
                XCTAssertFalse(device.name.isEmpty)
            }
        case .unavailable(let reason):
            XCTAssertTrue(reason.hasPrefix("MB-"), "Grund ohne Fehlercode: \(reason)")
        }
    }

    func testFullReportCanBeRenderedFromRealSystem() {
        let snapshot = SystemSnapshot.collect(using: probe)
        let report = DiagnosticReport.render(snapshot, redactor: Redactor.forCurrentUser())
        XCTAssertTrue(report.contains("[Grafik und Metal]"))
        XCTAssertTrue(report.contains("[Nicht geprüft]"))
    }
}

#endif
