// ByteFormatter.swift
//
// Formatiert Byte-Mengen in Binäreinheiten (KiB, MiB, GiB, ...).
// Bewusst ohne NumberFormatter, damit die Ausgabe auf jedem System
// und in jeder Spracheinstellung identisch ist (testbar).

public enum ByteFormatter {
    public static func format(_ bytes: UInt64) -> String {
        let units = ["B", "KiB", "MiB", "GiB", "TiB", "PiB"]
        var value = Double(bytes)
        var index = 0
        while value >= 1024 && index < units.count - 1 {
            value /= 1024
            index += 1
        }
        if index == 0 {
            return "\(bytes) B"
        }
        let rounded = (value * 10).rounded() / 10
        return "\(rounded) \(units[index])"
    }
}
