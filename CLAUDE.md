# supernova

Flutter-App zur Konfiguration und Steuerung von NovaStar-LED-Controllern, nach dem Vorbild von [NovaMac](https://github.com/maneak07/NovaMac) (MIT).
Plattformen: macOS, Windows, Linux, iPad, Android. Testgerät: VX1000 Pro.

## Planung

- Fachbegriffe stehen in `CONTEXT.md`; verwende sie in Code, Issues und Texten.
- Bezeichner in Code, Daten, Dateinamen und Labels schreiben Umlaute aus (ae, oe, ue, ss), z. B. `geraet`; Fließtext behält Umlaute.
- Aufgaben, Checklisten und Meilensteine stehen in den GitHub-Issues; lies das Issue vollständig, bevor du daran arbeitest. Board: https://github.com/users/zer0divisi0n/projects/3
- Analyse, Datenmodell und alle Entscheidungen: https://claude.ai/artifact/29mBDG4JQkg4vgZyVmTVK1 (Analyse-Doc)
- Reihenfolge: M0 Grundlagen → M1 Service lesen → M2 Service RAM → M3 Service Flash → M4 Live-Modus → M5 Release; später M6 Erweiterungen (USB, MCTRL, nachladbare Sprachpakete) und M7 NCP-Kabinettdateien.
- Git-Ablauf: `dev` → `main` → `release`. Branch je Issue von `dev`, Pull Request zurück nach `dev`. Getesteter Stand geht per Pull Request von `dev` nach `main`, veröffentlichte Versionen von `main` nach `release`.

## Technische Basis

- Flutter ab 3.47.
- UI mit [forui](https://forui.dev), Version fest gepinnt (noch vor 1.0; Updates bewusst einspielen).
- State-Management mit Riverpod 3 (#45). Riverpod bildet den Gesamtzustand ab: die Logik (`core`) nutzt das reine Dart-Paket `riverpod`, die App `flutter_riverpod`. Codec und Transports (`protocol`) bleiben ohne Riverpod, weil sie im eigenen Isolate laufen; ihre Nachrichten speisen Provider der Logik. `core` und `protocol` sind frei von Flutter und forui.
- Schreibbefehle laufen nur über ausdrückliche Methodenaufrufe nach Bestätigung und Backup, ohne automatische Wiederholung. Riverpod 3 wiederholt fehlgeschlagene Provider standardmäßig, daher ist Schreiben nie Teil eines Provider-Aufbaus.
- Monitoring- und Alarm-Provider in `core` bleiben dauerhaft aktiv, unabhängig davon, ob eine Ansicht sichtbar ist (Riverpod 3 pausiert Listener nicht sichtbarer Widgets).

## Architektur

Drei Schichten, Abhängigkeiten nur nach unten: **UI → Logik → Kommunikation**. Riverpod-Provider tragen den Zustand in Logik und UI.

- **Logik** hält den Kommandokatalog. Jedes Kommando ist genau einmal beschrieben, als Daten ohne Bytes und ohne Verbindung. Zwei Bereiche: **Gerätekommandos** (an LED-Controller und Empfangskarten) und **Softwarekommandos** (LED-Controller suchen, verbinden, Transport wählen, Screen-Layout aktualisieren, Stufe wechseln, Scharfschalten).
- **Codec** ist die einzige Stelle, die Bytes, Seriennummer und Prüfsumme kennt.
- **Transports** (TCP, USB-Seriell, Web-API, Wiedergabe von Mitschnitten) schicken fertige Rahmen hinter einer gemeinsamen Schnittstelle. Jede Plattform bietet nur die Transports, die sie kann (iPad: kein USB-Seriell).
- Die Kommunikation läuft in einem eigenen Isolate. Pro Verbindung genau eine offene Anfrage. Vorrang: Echtzeit → Bedienung → Monitoring. Ein wartender Echtzeit-Wert desselben Kommandos wird ersetzt, höchstens ~10 Sendungen/s.
- UI-Texte kommen über Übersetzungsschlüssel aus ARB-Dateien (`de`, `en`); Englisch ist Rückfall. Auch `bezeichnung` im Kommandokatalog ist ein Schlüssel.

## Protokoll (Register-Rahmen, TCP und Seriell gleich)

Anfrage `55 AA`, Antwort `AA 55`; auf jede Anfrage genau eine Antwort.

| Byte | Feld |
| --- | --- |
| 0–1 | Header |
| 2 | Ack/Status |
| 3 | Seriennummer |
| 4 / 5 | Quelle (`FE`) / Ziel (`FF` Broadcast, `00` LED-Controller) |
| 6 | Gerätetyp (`00` Sendekarte, `01` Empfangskarte) |
| 7 | Ausgang (`FF` alle) |
| 8–9 | Karte, LE (`FFFF` alle) |
| 10 | `00` lesen, `01` schreiben |
| 11 | reserviert |
| 12–15 | Register, LE |
| 16–17 | Datenlänge, LE |
| 18… | Daten, dann Prüfsumme LE |

Prüfsumme = Summe der Bytes ab Byte 2 bis zum letzten Datenbyte + `0x5555`, 16 Bit.
Diesen Aufbau haben wir aus den offiziellen Beispielen rekonstruiert, am LED-Controller ist er noch nicht bestätigt (#2). TCP-Port 5200 (NovaMac) vs. 15200 (offizielle Doku) ist offen.

Testvektoren aus dem offiziellen „VX Pro Series Control Protocol“:

- Helligkeit 100 %: `55 aa 00 00 fe ff 01 ff ff ff 01 00 01 00 00 02 01 00 ff 54 5b` (Wert = Prozent × 255 / 100, abgerundet)
- Preset 1 laden: `55 aa 00 00 fe 00 00 00 00 00 01 00 00 01 51 13 01 00 00 ba 56`
- Geräte-ID lesen (TCP): `55 aa 00 00 fe 00 00 00 00 00 00 00 02 00 00 00 02 00 57 56`
- Antwort Helligkeit OK: `aa 55 00 00 ff fe 01 ff ff ff 01 00 01 00 00 02 00 00 54 5a`

Bekannte Register: Helligkeit `0x02000001`, Preset `0x13510100`, Schwarzbild `0x02000100`, Testbild `0x02000101`, Freeze `0x02000102`, Mapping `0x01000088`. Kennzeichne jedes Register, das noch nicht am LED-Controller bestätigt ist.

## Sicherheitsregeln

- Jedes Schreiben auf LED-Controller oder Empfangskarten läuft erst nach Bestätigung durch den Nutzer, und vor jedem Schreiben wird ein Backup angelegt. Flash-Kommandos gibt es nur in der Stufe Expert, mit abgetipptem Bestätigungswort.
- Automatische Tests laufen gegen den Wiedergabe-Transport mit Mitschnitten. Schreibende Gerätekommandos gehen nur an den echten VX1000 Pro, wenn der Nutzer es in der Sitzung ausdrücklich freigibt.
- Code aus NovaMac übernimmst du mit Namensnennung (MIT). Das Projekt ist unabhängig und nicht mit NovaStar verbunden.
