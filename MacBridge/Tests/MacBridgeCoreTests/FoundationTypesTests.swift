// FoundationTypesTests.swift
//
// Tests für die Grundbausteine: ProbeValue, Fehlercodes, CPU-Architektur,
// Byte-Formatierung, Redactor und die portable Systemabfrage.
// Laufen auf Linux und macOS.

import Foundation
import XCTest
@testable import MacBridgeCore

final class FoundationTypesTests: XCTestCase {

    // MARK: ProbeValue

    func testProbeValueKnown() {
        let value: ProbeValue<Int> = .known(5)
        XCTAssertEqual(value.valueIfKnown, 5)
        XCTAssertNil(value.unavailableReason)
    }

    func testProbeValueUnavailable() {
        let value: ProbeValue<Int> = .unavailable(reason: "weil")
        XCTAssertNil(value.valueIfKnown)
        XCTAssertEqual(value.unavailableReason, "weil")
    }

    func testFailAddsErrorCodeToReason() {
        let value: ProbeValue<Int> = .fail(.readFailed, "Details")
        XCTAssertEqual(value.unavailableReason, "MB-SYS-001: Details")
    }

    // MARK: Fehlercodes

    func testErrorCodesAreUnique() {
        let codes = MBErrorCode.allCases.map { $0.code }
        XCTAssertEqual(Set(codes).count, codes.count)
    }

    func testErrorCodesHaveExpectedFormatAndSummary() {
        for errorCode in MBErrorCode.allCases {
            let matches = errorCode.code.range(of: "^MB-[A-Z]+-[0-9]{3}$", options: .regularExpression) != nil
            XCTAssertTrue(matches, "Ungültiges Format: \(errorCode.code)")
            XCTAssertFalse(errorCode.summary.isEmpty, "Leere Erklärung: \(errorCode.code)")
        }
    }

    // MARK: CPU-Architektur

    func testParseArchitecture() {
        XCTAssertEqual(CPUArchitecture.parse(machine: "arm64"), .arm64)
        XCTAssertEqual(CPUArchitecture.parse(machine: "aarch64"), .arm64)
        XCTAssertEqual(CPUArchitecture.parse(machine: "x86_64"), .x86_64)
        XCTAssertEqual(CPUArchitecture.parse(machine: "AMD64"), .x86_64)
        XCTAssertEqual(CPUArchitecture.parse(machine: " arm64\n"), .arm64)
        XCTAssertEqual(CPUArchitecture.parse(machine: "ppc"), .other("ppc"))
    }

    func testArchitectureDisplayNamesAreNotEmpty() {
        XCTAssertFalse(CPUArchitecture.arm64.displayName.isEmpty)
        XCTAssertFalse(CPUArchitecture.x86_64.displayName.isEmpty)
        XCTAssertTrue(CPUArchitecture.other("ppc").displayName.contains("ppc"))
    }

    func testCompiledForIsKnownOnSupportedBuildMachines() {
        // Auf allen von CI genutzten Runnern (arm64 oder x86_64) darf nie "other" herauskommen.
        let compiled = CPUArchitecture.compiledFor
        XCTAssertTrue(compiled == .arm64 || compiled == .x86_64, "Unerwartet: \(compiled)")
    }

    // MARK: Byte-Formatierung

    func testByteFormatter() {
        XCTAssertEqual(ByteFormatter.format(0), "0 B")
        XCTAssertEqual(ByteFormatter.format(512), "512 B")
        XCTAssertEqual(ByteFormatter.format(1024), "1.0 KiB")
        XCTAssertEqual(ByteFormatter.format(1536), "1.5 KiB")
        XCTAssertEqual(ByteFormatter.format(17_179_869_184), "16.0 GiB")
        XCTAssertEqual(ByteFormatter.format(107_374_182_400), "100.0 GiB")
    }

    // MARK: Redactor

    func testRedactorReplacesWholeWord() {
        let redactor = Redactor(sensitiveStrings: ["alice"])
        XCTAssertEqual(redactor.redact("Benutzer alice hier"), "Benutzer <entfernt> hier")
    }

    func testRedactorDoesNotBreakLongerWords() {
        let redactor = Redactor(sensitiveStrings: ["mac"])
        XCTAssertEqual(redactor.redact("macOS läuft auf mac"), "macOS läuft auf <entfernt>")
    }

    func testRedactorReplacesLongerStringsFirst() {
        let redactor = Redactor(sensitiveStrings: ["alice", "/Users/alice"])
        XCTAssertEqual(redactor.redact("/Users/alice/Library"), "<entfernt>/Library")
    }

    func testRedactorIgnoresVeryShortStrings() {
        let redactor = Redactor(sensitiveStrings: ["ab"])
        XCTAssertEqual(redactor.redact("ab"), "ab")
    }

    func testEmptyRedactorChangesNothing() {
        XCTAssertEqual(Redactor().redact("unverändert"), "unverändert")
    }

    func testRedactorForCurrentUserDoesNotCrash() {
        let redactor = Redactor.forCurrentUser()
        _ = redactor.redact("Beispieltext")
    }

    // MARK: Portable Systemabfrage (läuft auf Linux und macOS)

    func testPortableProbeReportsOperatingSystem() {
        let result = PortableSystemProbe().operatingSystem()
        guard let info = result.valueIfKnown else {
            XCTFail("Betriebssystem nicht ermittelt: \(result)")
            return
        }
        XCTAssertFalse(info.name.isEmpty)
        let matches = info.version.range(of: "^[0-9]+\\.[0-9]+\\.[0-9]+$", options: .regularExpression) != nil
        XCTAssertTrue(matches, "Ungültige Version: \(info.version)")
    }

    func testPortableProbeReportsMemory() {
        let result = PortableSystemProbe().physicalMemoryBytes()
        guard let bytes = result.valueIfKnown else {
            XCTFail("Arbeitsspeicher nicht ermittelt: \(result)")
            return
        }
        XCTAssertGreaterThan(bytes, 0)
    }

    func testPortableProbeFreeDiskIsEitherKnownOrExplained() {
        let result = PortableSystemProbe().freeDiskBytes()
        switch result {
        case .known:
            break
        case .unavailable(let reason):
            XCTAssertTrue(reason.hasPrefix("MB-"), "Grund ohne Fehlercode: \(reason)")
        }
    }

    func testPortableProbeAdmitsWhatItDoesNotKnow() {
        let probe = PortableSystemProbe()
        XCTAssertTrue(probe.hardwareArchitecture().unavailableReason?.hasPrefix("MB-SYS-002") == true)
        XCTAssertTrue(probe.processTranslation().unavailableReason?.hasPrefix("MB-SYS-002") == true)
        XCTAssertTrue(probe.cpu().unavailableReason?.hasPrefix("MB-SYS-002") == true)
        XCTAssertTrue(probe.metal().unavailableReason?.hasPrefix("MB-SYS-002") == true)
    }
}
