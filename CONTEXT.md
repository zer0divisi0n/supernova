# supernova

App for configuring, monitoring and controlling LED walls through NovaStar LED Controllers.

## Language

### Hardware

**LED Controller**:
The hardware box the app connects to and that drives the LED wall, e.g. VX1000 Pro or MCTRL300.
_Avoid_: Controller (alone), Device, Processor

**Sending Card**:
The sending unit inside an LED Controller; a target type in the protocol.
_Avoid_: Sender

**Output**:
An Ethernet output of the LED Controller that feeds a Chain of Cabinets.
_Avoid_: Port

**Chain**:
The Cabinets wired one after another on one Output.
_Avoid_: Daisy chain, String

**Cabinet**:
A physical unit of the LED wall, built from Panels, with one active Receiving Card and optionally a Backup Card; an instance of a Cabinet Type.
_Avoid_: Module, Tile

**Cabinet Type**:
The model of a Cabinet: manufacturer, dimensions, pixels and Receiving Card model.
_Avoid_: Cabinet model

**Panel**:
A single LED module inside a Cabinet.
_Avoid_: Module (for the Cabinet), Wall

**Receiving Card**:
The card in a Cabinet that receives image data from the Output and drives the Panels.
_Avoid_: Card (alone), Receiver

**Backup Card**:
An optional second Receiving Card in a Cabinet that takes over if the active one fails.
_Avoid_: Spare card

**Screen**:
A display area configured on an LED Controller, made of Cabinets.
_Avoid_: Wall, Display, Panel

**Screen Layout**:
The arrangement of a Screen's Cabinets: Output, position in the Chain, placement and size.
_Avoid_: Panel definition

**Preset**:
A state stored on the LED Controller (slots 1–10) that is loaded by a Command.
_Avoid_: Scene

**Group**:
A user-defined set of Screens, possibly across several LED Controllers; the fixed Group "All" contains every Screen of every connected LED Controller.
_Avoid_: Zone

### Commands

**Target**:
What a Device Command acts on: LED Controller, Screen, Output, Receiving Card or Group.
_Avoid_: Address

**Endpoint**:
How the app reaches an LED Controller: transport plus host and port, or a serial device path.
_Avoid_: Address, Connection string

**Command**:
An action of the app described in the command catalog.
_Avoid_: Instruction

**Device Command**:
A Command sent to an LED Controller or to Receiving Cards.

**App Command**:
A Command that only acts inside the app, e.g. discover, connect, change Level.
_Avoid_: Software command

### Operation

**Mode**:
What the user is doing: Service Mode or Live Mode.
_Avoid_: View

**Level**:
How much the interface shows: Basic, Advanced or Expert.
_Avoid_: Display mode, View

**Arm**:
To release Live Mode for a Target after PIN and confirmation.
_Avoid_: Activate live

**Project**:
The locally saved and exportable state of the app for one job: LED Controllers, Screens, Groups, settings. The LED Controller stays authoritative for the Screen Layout; the Project holds the last known state.
_Avoid_: Show, Setup, Configuration

### Files and sources

**Cabinet File**:
An RCFGX or NCP file for a Cabinet Type in a specific version.
_Avoid_: Config file

**Cabinet Library**:
All Cabinet Files available locally.
_Avoid_: RCFGX library

**Update Source**:
The remote directory from which Cabinet Files and language packs are downloaded.
_Avoid_: Remote directory

### Safety and diagnostics

**Snapshot**:
The state read before a write, which can be restored.
_Avoid_: Backup (reserved for Backup Card)

**Journal**:
The list of all writes, each referring to its Snapshot.
_Avoid_: Log, History

**Capture**:
The raw sequence of request and response frames of a connection.
_Avoid_: Recording, Trace

### German UI terms

German UI texts use these fixed equivalents; code, issues and docs stay English.

| Term | German |
| --- | --- |
| LED Controller | LED-Controller |
| Sending Card | Sendekarte |
| Output | Ausgang |
| Chain | Kette |
| Cabinet | Cabinet |
| Cabinet Type | Cabinet-Typ |
| Panel | Panel |
| Receiving Card | Empfangskarte |
| Backup Card | Backup-Karte |
| Screen | Bildschirm |
| Screen Layout | Bildschirm-Layout |
| Preset | Preset |
| Group (All) | Gruppe (Alle) |
| Target | Ziel |
| Command | Befehl |
| Mode / Service Mode / Live Mode | Modus / Service-Modus / Live-Modus |
| Level: Basic, Advanced, Expert | Stufe: Basis, Erweitert, Experte |
| Arm | Scharf schalten |
| Project | Projekt |
| Endpoint | Endpunkt |
| Cabinet File | Cabinet-Datei |
| Cabinet Library | Cabinet-Bibliothek |
| Update Source | Update-Quelle |
| Snapshot | Snapshot |
| Journal | Journal |
| Capture | Mitschnitt |

### Ambiguity notes

"Port" only means network ports (e.g. TCP 5200); Ethernet connections to Cabinets are Outputs. "Device" alone is not a domain term: say LED Controller, Receiving Card or Cabinet.
