// CommandLineRouter.swift
//
// Wertet die Kommandozeilen-Argumente aus und liefert Ausgabe und Exit-Code.
// Die Logik steckt bewusst in der Bibliothek (nicht in main.swift),
// damit sie ohne Prozessstart getestet werden kann.

import Foundation

public struct CommandResult: Equatable {
    public let output: String
    public let errorOutput: String
    public let exitCode: Int32

    public init(output: String, errorOutput: String, exitCode: Int32) {
        self.output = output
        self.errorOutput = errorOutput
        self.exitCode = exitCode
    }
}

public enum CommandLineRouter {
    public static let usage = """
        macbridge - Kompatibilitätswerkzeug (Pre-Alpha, Version \(MacBridgeVersion.current))

        Verwendung:
          macbridge doctor     Systemdiagnose ausgeben
          macbridge version    Versionsnummer ausgeben
          macbridge help       Diese Hilfe anzeigen

        MacBridge startet in dieser Version keine Windows-Programme.
        """

    /// Führt einen Befehl aus.
    /// - Parameter arguments: Argumente ohne Programmnamen.
    public static func run(
        arguments: [String],
        probe: SystemProbe,
        redactor: Redactor = Redactor(),
        now: Date = Date()
    ) -> CommandResult {
        guard let command = arguments.first else {
            return CommandResult(output: usage, errorOutput: "", exitCode: 0)
        }
        let rest = Array(arguments.dropFirst())

        switch command {
        case "help", "--help", "-h":
            return CommandResult(output: usage, errorOutput: "", exitCode: 0)

        case "version", "--version":
            return CommandResult(output: "macbridge \(MacBridgeVersion.current)", errorOutput: "", exitCode: 0)

        case "doctor":
            guard rest.isEmpty else {
                return failure(.unknownCommand, "\"doctor\" akzeptiert keine weiteren Argumente.")
            }
            let snapshot = SystemSnapshot.collect(using: probe)
            let report = DiagnosticReport.render(snapshot, generatedAt: now, redactor: redactor)
            return CommandResult(output: report, errorOutput: "", exitCode: 0)

        default:
            return failure(.unknownCommand, "Unbekannter Befehl \"\(command)\".")
        }
    }

    private static func failure(_ code: MBErrorCode, _ detail: String) -> CommandResult {
        let message = "Fehler \(code.code): \(detail)\nTipp: \"macbridge help\" zeigt die verfügbaren Befehle."
        return CommandResult(output: "", errorOutput: message, exitCode: 2)
    }
}
