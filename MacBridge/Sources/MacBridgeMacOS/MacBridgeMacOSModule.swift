// MacBridgeMacOSModule.swift
//
// Kleine, plattformunabhängige Deklaration, damit das Modul auch auf
// Nicht-macOS-Systemen (z. B. Linux-CI) nicht leer ist und sauber baut.
// Der eigentliche macOS-Code steht in MacSystemProbe.swift.

public enum MacBridgeMacOSModule {
    /// true, wenn das Modul auf macOS gebaut wurde und die macOS-Abfragen enthält.
    public static var isAvailable: Bool {
        #if os(macOS)
        return true
        #else
        return false
        #endif
    }
}
