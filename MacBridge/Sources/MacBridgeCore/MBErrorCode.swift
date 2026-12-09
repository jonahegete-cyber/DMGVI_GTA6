// MBErrorCode.swift
//
// Verständliche, stabile Fehlercodes im Format MB-<BEREICH>-<NNN>.
// Die Codes werden in Berichten und Fehlermeldungen ausgegeben, damit
// Probleme eindeutig gemeldet und dokumentiert werden können.

public enum MBErrorCode: String, CaseIterable, Sendable {
    /// Ein Systemwert konnte nicht gelesen werden (Systemaufruf fehlgeschlagen).
    case readFailed = "MB-SYS-001"
    /// Die Information gibt es auf dieser Plattform nicht oder sie wird dort nicht ermittelt.
    case unsupportedPlatform = "MB-SYS-002"
    /// Metal ist nicht nutzbar oder meldet keine Grafikgeräte.
    case metalUnavailable = "MB-SYS-003"
    /// Unbekannter Befehl oder ungültige Argumente auf der Kommandozeile.
    case unknownCommand = "MB-CLI-001"

    /// Der Code als Text, z. B. "MB-SYS-001".
    public var code: String {
        return rawValue
    }

    /// Kurze, verständliche Erklärung des Fehlers.
    public var summary: String {
        switch self {
        case .readFailed:
            return "Ein Systemwert konnte nicht gelesen werden."
        case .unsupportedPlatform:
            return "Diese Information wird auf dieser Plattform nicht ermittelt."
        case .metalUnavailable:
            return "Metal ist nicht verfügbar oder meldet keine Grafikgeräte."
        case .unknownCommand:
            return "Unbekannter Befehl oder ungültige Argumente."
        }
    }
}
