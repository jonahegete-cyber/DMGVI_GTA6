// ProbeValue.swift
//
// Ergebnis einer Systemabfrage. Jede Information ist entweder bekannt
// oder ausdrücklich "nicht verfügbar" mit einem Grund. Es wird nie
// ein Wert geraten oder ein Standardwert vorgetäuscht.

public enum ProbeValue<Value> {
    /// Der Wert wurde erfolgreich ermittelt.
    case known(Value)
    /// Der Wert konnte nicht ermittelt werden. `reason` erklärt warum.
    case unavailable(reason: String)

    /// Der Wert, falls bekannt; sonst nil.
    public var valueIfKnown: Value? {
        if case .known(let value) = self {
            return value
        }
        return nil
    }

    /// Der Grund, falls nicht verfügbar; sonst nil.
    public var unavailableReason: String? {
        if case .unavailable(let reason) = self {
            return reason
        }
        return nil
    }

    /// Kurzform für "nicht verfügbar" mit MacBridge-Fehlercode im Grund.
    public static func fail(_ code: MBErrorCode, _ detail: String) -> ProbeValue<Value> {
        return .unavailable(reason: "\(code.code): \(detail)")
    }
}

extension ProbeValue: Equatable where Value: Equatable {}
extension ProbeValue: Sendable where Value: Sendable {}
