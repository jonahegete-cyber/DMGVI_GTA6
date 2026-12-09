// Redactor.swift
//
// Entfernt persönliche Daten (z. B. Benutzername, Home-Verzeichnis) aus Texten,
// bevor sie ausgegeben werden. Der Diagnosebericht fragt solche Daten zwar gar
// nicht erst ab; der Redactor ist eine zusätzliche Absicherung.
//
// Regeln:
//  - Zeichenketten mit weniger als 3 Zeichen werden ignoriert (zu viele Fehltreffer).
//  - Es werden nur ganze "Wörter" ersetzt: Ein Benutzername "mac" verändert
//    daher "macOS" nicht.
//  - Längere Zeichenketten werden zuerst ersetzt (Pfad vor Benutzername).

import Foundation

public struct Redactor {
    public static let placeholder = "<entfernt>"

    private let sensitiveStrings: [String]

    public init(sensitiveStrings: [String] = []) {
        let filtered = sensitiveStrings.filter { $0.count >= 3 }
        let unique = Array(Set(filtered))
        self.sensitiveStrings = unique.sorted { lhs, rhs in
            if lhs.count != rhs.count {
                return lhs.count > rhs.count
            }
            return lhs < rhs
        }
    }

    /// Redactor für den aktuell angemeldeten Benutzer (Benutzername und Home-Verzeichnis).
    public static func forCurrentUser() -> Redactor {
        return Redactor(sensitiveStrings: [NSUserName(), NSHomeDirectory()])
    }

    /// Ersetzt alle bekannten sensiblen Zeichenketten durch den Platzhalter.
    public func redact(_ text: String) -> String {
        var result = text
        for sensitive in sensitiveStrings {
            let pattern = "(?<![A-Za-z0-9])"
                + NSRegularExpression.escapedPattern(for: sensitive)
                + "(?![A-Za-z0-9])"
            guard let regex = try? NSRegularExpression(pattern: pattern) else {
                continue
            }
            let range = NSRange(result.startIndex..., in: result)
            result = regex.stringByReplacingMatches(
                in: result,
                options: [],
                range: range,
                withTemplate: NSRegularExpression.escapedTemplate(for: Redactor.placeholder)
            )
        }
        return result
    }
}
