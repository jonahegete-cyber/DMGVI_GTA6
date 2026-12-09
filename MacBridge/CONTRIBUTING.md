# Mitwirken an MacBridge

Danke, dass du mithelfen möchtest. MacBridge ist ein junges Pre-Alpha-Projekt. Bitte lies diese Regeln, bevor du etwas einreichst.

## Unverhandelbare Regeln

1. **Keine Spieldateien oder Assets** im Repository, in Issues oder in Pull Requests. Auch keine Windows-Installer, Wine-Prefixe oder proprietäre Binaries (zum Beispiel Apples D3DMetal oder den Metal Shader Converter).
2. **Keine Umgehung von Kopierschutz (DRM) oder Anti-Cheat.** Beiträge, die das versuchen, werden abgelehnt. Das gilt auch für „Tweaks“, „Patches“ oder „Profile“ mit diesem Zweck.
3. **Keine Raubkopien, Leaks oder inoffiziellen Spiel-Ports.** Weder Dateien noch Links dorthin.
4. **Keine falschen Versprechen.** Funktionen gelten erst als „funktioniert“, wenn sie auf echter Hardware getestet wurden. Alles andere wird als *ungetestet*, *experimentell* oder *TODO* gekennzeichnet.
5. **Keine geratenen Werte.** Was nicht ermittelt werden konnte, wird als „unbekannt“ mit Grund ausgegeben.
6. **Datenschutz:** Keine Telemetrie. Logs und Berichte dürfen keine unnötigen persönlichen Daten enthalten.
7. **Lizenzen:** Neue Abhängigkeiten nur, wenn die Lizenz mit Apache-2.0 vereinbar ist. Jede Abhängigkeit mit Name, Version, Lizenz und Quelle im Pull Request nennen. Fremden Code nicht ungeprüft übernehmen.

## Entwicklung

Voraussetzungen: macOS 13+ und Swift 5.9+ (Xcode 15+ oder Command Line Tools). Auf Linux lassen sich die plattformunabhängigen Teile bauen und testen.

```sh
swift build
swift test
swift run macbridge doctor
```

Aufbau:

- `Sources/MacBridgeCore` – plattformunabhängige Logik, nur Foundation
- `Sources/MacBridgeMacOS` – alles, was Apple-spezifische Schnittstellen nutzt (sysctl, Metal)
- `Sources/macbridge` – Kommandozeile, enthält keine Logik

Regeln für Code:

- macOS-spezifischer Code gehört nach `MacBridgeMacOS`, nicht nach `MacBridgeCore`.
- Neue Systemabfragen laufen über das Protokoll `SystemProbe` und liefern `ProbeValue` (bekannt oder nicht verfügbar mit Grund und Fehlercode).
- Jede neue Logik braucht Unit-Tests. Plattformunabhängige Tests müssen auf Linux und macOS laufen.
- Nur dokumentierte APIs verwenden. Keine erfundenen Funktionen.
- Kommentare erklären das Warum. Nicht Implementiertes mit `TODO` oder „experimentell“ kennzeichnen.

## Pull Requests

1. Forke das Repository oder erstelle einen Branch (`feature/kurzer-name`).
2. Halte Änderungen klein und zusammenhängend.
3. Der Workflow **Tests** muss grün sein (Linux und macOS).
4. Beschreibe im Pull Request: Was wurde geändert, warum, wie wurde es getestet.
5. Kennzeichne ausdrücklich, was **nur auf einem echten Mac** geprüft werden kann und ob du das getan hast (Modell, macOS-Version).

## Fehler und Kompatibilitätsberichte

- Bei Fehlern bitte die Ausgabe von `macbridge doctor` anhängen. Prüfe sie vorher auf persönliche Daten.
- Sicherheitsprobleme **nicht** als öffentliches Issue melden, sondern wie in [SECURITY.md](SECURITY.md) beschrieben.

## Mit dem iPhone arbeiten

Beiträge sind auch komplett über den Browser möglich (GitHub-Weboberfläche). Nutze Branches und prüfe den Tab **Actions**, bevor du einen Pull Request zusammenführst.

## Lizenz

Mit deinem Beitrag stimmst du zu, dass er unter der [Apache License 2.0](LICENSE) veröffentlicht wird.
