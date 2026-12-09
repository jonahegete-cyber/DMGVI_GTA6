// main.swift – Einstiegspunkt des Kommandozeilenprogramms "macbridge".
//
// Enthält keine Logik: Argumente werden an CommandLineRouter (MacBridgeCore)
// übergeben, hier wird nur das passende Systemabfrage-Objekt gewählt
// und die Ausgabe geschrieben.

import Foundation
import MacBridgeCore

#if os(macOS)
import MacBridgeMacOS
let probe: SystemProbe = MacSystemProbe()
#else
let probe: SystemProbe = PortableSystemProbe()
#endif

let result = CommandLineRouter.run(
    arguments: Array(CommandLine.arguments.dropFirst()),
    probe: probe,
    redactor: Redactor.forCurrentUser(),
    now: Date()
)

if !result.output.isEmpty {
    print(result.output)
}
if !result.errorOutput.isEmpty {
    FileHandle.standardError.write(Data((result.errorOutput + "\n").utf8))
}
exit(result.exitCode)
