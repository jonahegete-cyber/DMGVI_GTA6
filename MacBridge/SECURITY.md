# Sicherheitsrichtlinie

## Unterstützte Versionen

MacBridge befindet sich im Pre-Alpha-Stadium. Sicherheitskorrekturen gibt es nur für den aktuellen Stand des Branches `main`. Es existieren noch keine stabilen Releases.

## Eine Sicherheitslücke melden

**Bitte melde Sicherheitslücken nicht als öffentliches Issue.**

Nutze stattdessen die private Meldefunktion von GitHub:

1. Öffne die Startseite dieses Repositories.
2. Tippe auf den Tab **Security**.
3. Tippe auf **Report a vulnerability** und beschreibe das Problem.

Wenn diese Schaltfläche nicht angezeigt wird, eröffne ein öffentliches Issue **ohne technische Details** („Ich möchte eine Sicherheitslücke melden“) und bitte um einen privaten Kontaktweg.

Bitte nenne in der Meldung:

- betroffene Version beziehungsweise Commit
- Beschreibung und mögliche Auswirkung
- Schritte zur Reproduktion
- falls vorhanden: Vorschlag für eine Korrektur

Das Projekt wird ehrenamtlich betreut. Wir bemühen uns, Meldungen zeitnah zu beantworten, können aber keine feste Reaktionszeit garantieren. Es gibt kein Bug-Bounty-Programm.

## Geltungsbereich

Im Geltungsbereich:

- der Quellcode in diesem Repository
- die GitHub-Actions-Workflows
- unbeabsichtigte Weitergabe persönlicher Daten durch Berichte oder Logs

Nicht im Geltungsbereich:

- Sicherheitslücken in Drittsoftware wie Wine, DXVK, VKD3D-Proton, MoltenVK oder Apple-Frameworks: bitte beim jeweiligen Projekt melden
- Schwachstellen in Spielen oder deren Kopierschutz- und Anti-Cheat-Systemen

## Datenschutz

MacBridge sendet keine Daten an Dritte. Es gibt keine Telemetrie. Der Diagnosebericht wird nur lokal ausgegeben und kann vom Nutzer selbst geteilt werden. Bitte prüfe jeden Bericht auf persönliche Daten, bevor du ihn veröffentlichst.

## Sicherheitsrelevante Projektregeln

- Es werden keine Spieldateien, geleakten Builds oder Raubkopien verwendet oder verlinkt.
- Heruntergeladene Binaries aus fremden Quellen sind niemals Teil des Repositories.
- Die in GitHub Actions erzeugten Builds sind nicht signiert und nicht notarisiert. Verwende sie nur, wenn du ihre Herkunft prüfen kannst.
