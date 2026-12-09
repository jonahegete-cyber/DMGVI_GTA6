// DiagnosticReportTests.swift
//
// Tests für den Diagnosebericht und den Kommandozeilen-Router.
// Verwenden FakeSystemProbe, benötigen also weder macOS noch Metal.

import Foundation
import XCTest
@testable import MacBridgeCore

final class DiagnosticReportTests: XCTestCase {

    func testFullSnapshotShowsAllKnownValues() {
        let snapshot = SystemSnapshot.collect(using: FakeSystemProbe())
        let report = DiagnosticReport.render(snapshot, version: "9.9.9")

        XCTAssertTrue(report.contains("MacBridge Diagnosebericht"))
        XCTAssertTrue(report.contains("9.9.9 (Pre-Alpha)"))
        XCTAssertTrue(report.contains(": macOS 14.5.0"))
        XCTAssertTrue(report.contains(": arm64 (ARM64)"))
        XCTAssertTrue(report.contains("nein (Programm läuft nativ)"))
        XCTAssertTrue(report.contains(": Apple M2 Pro"))
        XCTAssertTrue(report.contains(": 16.0 GiB"))
        XCTAssertTrue(report.contains(": 100.0 GiB"))
        XCTAssertTrue(report.contains("Gerät 1: Apple M2 Pro"))
        XCTAssertTrue(report.contains(": 12.0 GiB"))
        XCTAssertTrue(report.contains("apple7, apple8, metal3"))
    }

    func testUnavailableValuesAreMarkedUnknownWithReason() {
        let snapshot = SystemSnapshot.collect(using: FakeSystemProbe.allUnavailable())
        let report = DiagnosticReport.render(snapshot)

        let needle = "unbekannt (MB-SYS-002: Test)"
        let count = report.components(separatedBy: needle).count - 1
        // Betriebssystem, Hardware-Architektur, Rosetta, Prozessor, Arbeitsspeicher, Speicherplatz, Metal
        XCTAssertEqual(count, 7)

        // Es dürfen keine erfundenen Werte auftauchen.
        XCTAssertFalse(report.contains("GiB"))
        XCTAssertFalse(report.contains("Apple"))
        XCTAssertFalse(report.contains("nil"))
        XCTAssertFalse(report.contains("(null)"))
    }

    func testReportNeverClaimsUncheckedFeaturesAsSupported() {
        let snapshot = SystemSnapshot.collect(using: FakeSystemProbe())
        let report = DiagnosticReport.render(snapshot)
        XCTAssertTrue(report.contains("Vulkan / MoltenVK / KosmicKrisp"))
        XCTAssertTrue(report.contains("nicht geprüft (geplant: Phase 4)"))
        XCTAssertTrue(report.contains("Wine"))
        XCTAssertTrue(report.contains("nicht geprüft (geplant: Phase 3)"))
    }

    func testRosettaStateIsShown() {
        var probe = FakeSystemProbe()
        probe.translation = .known(.translatedByRosetta)
        let report = DiagnosticReport.render(SystemSnapshot.collect(using: probe))
        XCTAssertTrue(report.contains("ja (Programm läuft unter Rosetta 2)"))
    }

    func testPartiallyKnownCPUShowsUnknownForMissingFields() {
        var probe = FakeSystemProbe()
        probe.cpuInfo = .known(CPUInfo(model: nil, physicalCores: nil, logicalCores: 8))
        let report = DiagnosticReport.render(SystemSnapshot.collect(using: probe))
        XCTAssertTrue(report.contains("Modell"))
        XCTAssertTrue(report.contains(": unbekannt"))
        XCTAssertTrue(report.contains(": 8"))
    }

    func testRedactorIsAppliedToReport() {
        var probe = FakeSystemProbe()
        probe.metalInfo = .known(MetalInfo(devices: [
            MetalDeviceInfo(
                name: "alice GPU",
                isLowPower: false,
                isHeadless: false,
                hasUnifiedMemory: true,
                recommendedMaxWorkingSetBytes: nil,
                supportedFamilies: []
            )
        ]))
        let snapshot = SystemSnapshot.collect(using: probe)
        let report = DiagnosticReport.render(snapshot, redactor: Redactor(sensitiveStrings: ["alice"]))
        XCTAssertFalse(report.contains("alice"))
        XCTAssertTrue(report.contains("<entfernt> GPU"))
        XCTAssertTrue(report.contains("keine der geprüften Familien gemeldet"))
    }

    func testGeneratedAtIsFormattedInUTC() {
        let snapshot = SystemSnapshot.collect(using: FakeSystemProbe())
        let report = DiagnosticReport.render(snapshot, generatedAt: Date(timeIntervalSince1970: 0))
        XCTAssertTrue(report.contains("1970-01-01T00:00:00Z"))
    }

    func testReportIsDeterministic() {
        let snapshot = SystemSnapshot.collect(using: FakeSystemProbe())
        XCTAssertEqual(
            DiagnosticReport.render(snapshot, version: "1.0.0"),
            DiagnosticReport.render(snapshot, version: "1.0.0")
        )
    }
}

final class CommandLineRouterTests: XCTestCase {

    func testNoArgumentsShowsUsage() {
        let result = CommandLineRouter.run(arguments: [], probe: FakeSystemProbe())
        XCTAssertEqual(result.exitCode, 0)
        XCTAssertTrue(result.output.contains("macbridge doctor"))
        XCTAssertTrue(result.errorOutput.isEmpty)
    }

    func testHelpVariants() {
        for argument in ["help", "--help", "-h"] {
            let result = CommandLineRouter.run(arguments: [argument], probe: FakeSystemProbe())
            XCTAssertEqual(result.exitCode, 0, "Argument: \(argument)")
            XCTAssertTrue(result.output.contains("Verwendung"), "Argument: \(argument)")
        }
    }

    func testVersion() {
        let result = CommandLineRouter.run(arguments: ["version"], probe: FakeSystemProbe())
        XCTAssertEqual(result.exitCode, 0)
        XCTAssertEqual(result.output, "macbridge \(MacBridgeVersion.current)")
    }

    func testDoctorPrintsReport() {
        let result = CommandLineRouter.run(
            arguments: ["doctor"],
            probe: FakeSystemProbe(),
            now: Date(timeIntervalSince1970: 0)
        )
        XCTAssertEqual(result.exitCode, 0)
        XCTAssertTrue(result.errorOutput.isEmpty)
        XCTAssertTrue(result.output.contains("MacBridge Diagnosebericht"))
        XCTAssertTrue(result.output.contains("[Grafik und Metal]"))
        XCTAssertTrue(result.output.contains("1970-01-01T00:00:00Z"))
    }

    func testDoctorSucceedsEvenWhenEverythingIsUnknown() {
        let result = CommandLineRouter.run(arguments: ["doctor"], probe: FakeSystemProbe.allUnavailable())
        XCTAssertEqual(result.exitCode, 0)
        XCTAssertTrue(result.output.contains("unbekannt"))
    }

    func testDoctorRejectsExtraArguments() {
        let result = CommandLineRouter.run(arguments: ["doctor", "--json"], probe: FakeSystemProbe())
        XCTAssertEqual(result.exitCode, 2)
        XCTAssertTrue(result.output.isEmpty)
        XCTAssertTrue(result.errorOutput.contains("MB-CLI-001"))
    }

    func testUnknownCommandFailsWithErrorCode() {
        let result = CommandLineRouter.run(arguments: ["start-game"], probe: FakeSystemProbe())
        XCTAssertEqual(result.exitCode, 2)
        XCTAssertTrue(result.output.isEmpty)
        XCTAssertTrue(result.errorOutput.contains("MB-CLI-001"))
        XCTAssertTrue(result.errorOutput.contains("start-game"))
    }
}
