# MacBridge

**Ein Open-Source-Projekt, das langfristig Windows-PC-Spiele unter macOS startbar machen soll.**
*(English: an open-source project that aims to make Windows PC games runnable on macOS. The documentation is currently in German.)*

> ## Status: Pre-Alpha – es läuft noch kein Windows-Programm
>
> MacBridge startet in der aktuellen Version **keine** Windows-Spiele und **keine** Windows-Programme.
> Das Projekt hat gerade erst begonnen. Es gibt bisher nur ein Diagnosewerkzeug (`macbridge doctor`).

## Was ist MacBridge?

MacBridge soll eine benutzerfreundliche Verwaltungs- und Diagnoseschicht **um bestehende Open-Source-Technologien** werden:

- [Wine](https://www.winehq.org/) als Windows-Kompatibilitätsschicht
- DXVK / DXMT für DirectX 9–11 sowie VKD3D-Proton für DirectX 12 (jeweils noch zu prüfen)
- Vulkan-über-Metal-Schichten (MoltenVK, KosmicKrisp), soweit Hardware und macOS-Version das erlauben

MacBridge ist **keine** eigene Windows-Emulation und **keine** neu erfundene DirectX-Implementierung.
Geplant sind unter anderem: Wine-Prefixe pro Spiel, Spielprofile, verständliche Fehlermeldungen,
Diagnoseberichte, Eingabe-/Controller-Konfiguration und eine Kompatibilitätsdatenbank.

Die Recherche und Machbarkeitsanalyse (Phase 0) beschreibt, was realistisch ist und was nicht.

## Was funktioniert heute?

| Funktion | Status |
|---|---|
| `macbridge doctor`: Diagnosebericht (Betriebssystem, Architektur, Prozessor, Arbeitsspeicher, freier Speicherplatz, Metal-Geräte) | Code vorhanden, **auf echter Mac-Hardware noch nicht getestet** |
| `macbridge version`, `macbridge help` | Code vorhanden |
| Automatisierte Tests auf Linux und macOS (GitHub Actions) | eingerichtet; Ergebnisse siehe Actions-Tab |
| Alles andere (Wine, Grafik, Audio, Controller, Oberfläche, Spiele) | **nicht implementiert** |

## Teststatus

- Der Code wurde **ohne Zugriff auf einen Mac** geschrieben.
- Die macOS-spezifischen Abfragen (`sysctl`, Metal) sind bisher **nur** durch den Build auf GitHub-macOS-Runnern geprüft worden, **nicht** auf einem echten Mac mit realer GPU.
- Erst wenn ein Mensch den Bericht auf einem echten Mac geprüft und hier dokumentiert hat, gilt die Funktion als getestet. Bis dahin steht hier ausdrücklich: **ungetestet**.

## Zum Diagnosebericht

- Nicht ermittelte Werte werden als **„unbekannt“** (mit Grund und Fehlercode) ausgegeben. „Unbekannt“ heißt *nicht ermittelt*, nicht *nicht unterstützt*.
- Vulkan/MoltenVK, DirectX-Kompatibilität und Wine werden aktuell **nicht geprüft** und im Bericht ausdrücklich so aufgeführt.
- „Arbeitsspeicher“ ist der **installierte** Speicher. Freier Arbeitsspeicher wird nicht gemessen, weil der Wert stark schwankt.
- Der Bericht wird nur lokal ausgegeben. Es gibt keine Telemetrie und keine automatische Übertragung.
- Der Bericht fragt keine Benutzernamen, Hostnamen oder Pfade ab; bekannte Benutzerdaten werden zusätzlich entfernt.

## Installation

Es gibt **noch keine fertigen Pakete oder Installer**. MacBridge kann nur aus dem Quellcode gebaut werden.

Voraussetzungen:

- macOS 13 oder neuer
- Swift 5.9 oder neuer (enthalten in Xcode 15+ oder in den Xcode Command Line Tools)

```sh
git clone <URL-dieses-Repositories>
cd MacBridge
swift build
swift run macbridge doctor
```

Tests ausführen:

```sh
swift test
```

Hinweis: Die in GitHub Actions erzeugten Entwickler-Builds sind **nicht signiert und nicht notarisiert**.

## Projektstruktur

```
Package.swift                         Swift-Paket (keine externen Abhängigkeiten)
Sources/MacBridgeCore/                plattformunabhängige Logik (Bericht, Befehle, Fehlercodes)
Sources/MacBridgeMacOS/               macOS-spezifische Systemabfragen (sysctl, Metal)
Sources/macbridge/                    Kommandozeilenprogramm
Tests/MacBridgeCoreTests/             automatisierte Tests
.github/workflows/                    CI: Tests und Builds
```

macOS-spezifischer Code ist bewusst von der übrigen Logik getrennt, damit die Logik auch auf Linux-CI-Runnern getestet werden kann.

## Was MacBridge nicht tut

- MacBridge enthält und verteilt **keine Spieldateien**, keine Windows-Dateien und keine proprietären Binaries.
- MacBridge entwickelt **keine** Umgehung von Kopierschutz (DRM) oder Anti-Cheat-Systemen und unterstützt keine solchen Umgehungen.
- MacBridge verwendet und verlinkt **keine** Raubkopien, geleakten Builds oder inoffiziellen „Ports“ von Spielen.
- Spiele müssen rechtmäßig erworben sein.

## Zielspiel GTA VI

Grand Theft Auto VI ist ein langfristiges Testziel. **Es wird nicht behauptet, dass es funktioniert.**
Stand der öffentlichen Informationen bei Projektbeginn: Das Spiel ist für PlayStation 5 und Xbox Series X|S erschienen; eine PC-Version wurde von Rockstar nicht angekündigt.
Solange es keine offizielle PC-Version gibt, ist GTA VI hier **nicht getestet und nicht unterstützt**.
Sollte sich später zeigen, dass ein Spiel technisch nicht unterstützt werden kann (zum Beispiel wegen Kernel-Anti-Cheat), zeigt MacBridge das ehrlich an und dokumentiert die Gründe.

## Roadmap (Kurzfassung)

0. Recherche und Machbarkeit – abgeschlossen
1. Projektgrundlage (dieses Repository) – in Arbeit
2. Systemerkennung (GPU, Metal-Fähigkeiten) – geplant
3. Wine-Integration – geplant
4. Grafiksystem – geplant
5. Benutzeroberfläche – geplant
6. Spielkompatibilität und Datenbank – geplant
7. GTA-VI-Forschung – erst nach offizieller PC-Version
8. Veröffentlichung – geplant

Voraussetzung für alles ab Phase 3: Tests auf echter Mac-Hardware.

## Mitmachen und Sicherheit

- Beiträge: siehe [CONTRIBUTING.md](CONTRIBUTING.md)
- Sicherheitslücken melden: siehe [SECURITY.md](SECURITY.md)

## Haftungsausschluss

MacBridge steht in keiner Verbindung zu Apple Inc., Rockstar Games, Take-Two Interactive oder Microsoft und wird von diesen weder unterstützt noch gefördert. Alle Marken gehören ihren jeweiligen Inhabern. Die Software wird „wie besehen“ ohne Gewährleistung bereitgestellt (siehe Lizenz).

## Lizenz

Apache License 2.0, siehe [LICENSE](LICENSE).
Das Projekt hat aktuell keine Abhängigkeiten außer der Swift-Standardbibliothek, Foundation und den Apple-Systemframeworks (Darwin, Metal).
