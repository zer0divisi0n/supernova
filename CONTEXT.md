# supernova

App zur Konfiguration, Überwachung und Steuerung von LED-Wänden über NovaStar-LED-Controller.

## Language

### Hardware

**LED-Controller**:
Die Hardware-Box, mit der sich die App verbindet und die die LED-Wand ansteuert, z. B. VX1000 Pro oder MCTRL300.
_Avoid_: Controller, Gerät, Prozessor

**Sendekarte**:
Die Sendeeinheit innerhalb eines LED-Controllers; im Protokoll ein Zieltyp.
_Avoid_: Sender

**Ausgang**:
Ein Ethernet-Ausgang des LED-Controllers, an dem eine Kette von Kabinetten hängt.
_Avoid_: Port

**Kette**:
Die Kabinette, die an einem Ausgang hintereinander verkabelt sind.
_Avoid_: Strang, Daisy-Chain

**Kabinett**:
Eine physische Einheit der LED-Wand, aufgebaut aus Panels, mit einer aktiven Empfangskarte und optional einer Reservekarte; ein Exemplar eines Kabinetttyps.
_Avoid_: Cabinet, Modul

**Kabinetttyp**:
Das Modell eines Kabinetts: Hersteller, Maße, Pixel und Empfangskarten-Modell.
_Avoid_: Cabinet-Modell

**Panel**:
Ein einzelnes LED-Modul innerhalb eines Kabinetts.
_Avoid_: Modul (für das Kabinett), Wand

**Empfangskarte**:
Die Karte im Kabinett, die Bilddaten vom Ausgang empfängt und die Panels ansteuert.
_Avoid_: Receiving Card, Karte

**Screen**:
Ein auf einem LED-Controller konfigurierter Anzeigebereich aus Kabinetten.
_Avoid_: Wand, Bildschirm, Panel

**Screen-Layout**:
Die Anordnung der Kabinette eines Screens: Ausgang, Position in der Kette, Lage und Größe.
_Avoid_: Panel-Definition

**Preset**:
Ein auf dem LED-Controller gespeicherter Zustand (Speicherplatz 1–10), der per Kommando geladen wird.
_Avoid_: Szene

**Gruppe**:
Eine vom Nutzer zusammengestellte Menge von Screens, auch über mehrere LED-Controller hinweg; die feste Gruppe „Alle“ umfasst alle Screens aller verbundenen LED-Controller.
_Avoid_: Zone

### Kommandos

**Ziel**:
Das, worauf ein Gerätekommando wirkt: LED-Controller, Screen, Ausgang, Empfangskarte oder Gruppe.
_Avoid_: Target, Adresse

**Kommando**:
Eine im Kommandokatalog beschriebene Aktion der App.
_Avoid_: Befehl

**Gerätekommando**:
Ein Kommando, das an einen LED-Controller oder an Empfangskarten geht.
_Avoid_: Device-Kommando

**Softwarekommando**:
Ein Kommando, das nur in der App wirkt, z. B. suchen, verbinden, Stufe wechseln.
_Avoid_: Software-Befehl

### Bedienung

**Modus**:
Was der Nutzer gerade tut: Service-Modus oder Live-Modus.
_Avoid_: Ansicht

**Stufe**:
Wie viel die Oberfläche zeigt: Basic, Advanced oder Expert.
_Avoid_: Anzeigemodus, Level, Ansicht

**Scharfschalten**:
Das Freigeben des Live-Modus für ein Ziel nach PIN und Bestätigung.
_Avoid_: Live aktivieren, Armen

**Projekt**:
Der lokal gespeicherte und exportierbare Stand der App für einen Einsatz: LED-Controller, Screens, Gruppen, Einstellungen. Maßgeblich für das Screen-Layout bleibt der LED-Controller; das Projekt hält den zuletzt bekannten Stand.
_Avoid_: Show, Setup, Konfiguration

### Hinweis zur Mehrdeutigkeit

„Port“ meint nur Netzwerk-Ports (z. B. TCP 5200); Ethernet-Anschlüsse zu den Kabinetten heißen Ausgang. „Gerät“ ist kein Fachbegriff: gemeint ist LED-Controller, Empfangskarte oder Kabinett.

### Dateien und Quellen

**Kabinettdatei**:
Eine RCFGX- oder NCP-Datei für einen Kabinetttyp in einer bestimmten Version.
_Avoid_: Konfigurationsdatei

**Kabinett-Bibliothek**:
Alle lokal verfügbaren Kabinettdateien.
_Avoid_: RCFGX-Bibliothek

**Update-Quelle**:
Das entfernte Verzeichnis, aus dem Kabinettdateien und Sprachpakete geladen werden.
_Avoid_: Remote-Verzeichnis

### Sicherheit und Diagnose

**Backup**:
Der vor einem Schreibvorgang gelesene Zustand, der sich zurückspielen lässt.

**Journal**:
Die Liste aller Schreibvorgänge, jeweils mit Verweis auf ihr Backup.
_Avoid_: Log, Verlauf

**Mitschnitt**:
Die rohe Folge von Anfrage- und Antwort-Rahmen einer Verbindung.
_Avoid_: Aufnahme, Trace
