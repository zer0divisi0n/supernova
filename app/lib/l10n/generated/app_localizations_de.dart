// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Supernova';

  @override
  String get sectionLedControllers => 'LED-Controller';

  @override
  String get sectionScreens => 'Bildschirme';

  @override
  String get sectionGroups => 'Gruppen';

  @override
  String get sectionCabinetLibrary => 'Cabinet-Bibliothek';

  @override
  String get sectionJournal => 'Journal';

  @override
  String get sectionSettings => 'Einstellungen';

  @override
  String get levelBasic => 'Basis';

  @override
  String get levelAdvanced => 'Erweitert';

  @override
  String get levelExpert => 'Experte';

  @override
  String get armLiveMode => 'Live-Modus scharf schalten';

  @override
  String get endLiveMode => 'Live-Modus beenden';

  @override
  String get liveArmed => 'Live';

  @override
  String get armConfirmTitle => 'Live-Modus scharf schalten?';

  @override
  String get armConfirmBody =>
      'Live-Funktionen schreiben sofort auf die LED-Wand. Service-Schreibzugriffe sind gesperrt, solange der Live-Modus läuft.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String typeToConfirm(String word) {
    return 'Zum Bestätigen $word eingeben';
  }

  @override
  String get arm => 'Scharf schalten';

  @override
  String get connect => 'Verbinden';

  @override
  String get disconnect => 'Trennen';

  @override
  String get connectionDisconnected => 'Getrennt';

  @override
  String connectionConnecting(int attempt) {
    return 'Verbindungsaufbau (Versuch $attempt)';
  }

  @override
  String get connectionConnected => 'Verbunden';

  @override
  String connectionDegraded(int missed) {
    return 'Instabil: $missed Antworten verpasst';
  }

  @override
  String connectionLost(int seconds) {
    return 'Verbindung verloren: neuer Versuch in $seconds s';
  }

  @override
  String get noLedControllers => 'Keine LED-Controller';

  @override
  String connectionStatus(String ledController, String state) {
    return '$ledController: $state';
  }

  @override
  String screenCabinets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Cabinets',
      one: '1 Cabinet',
    );
    return '$_temp0';
  }

  @override
  String get comingSoon => 'Folgt bald';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get settingsTheme => 'Darstellung';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get settingsAbout => 'Über Supernova';

  @override
  String get independenceNotice =>
      'Supernova ist ein unabhängiges Projekt. Es steht in keiner Verbindung zu NovaStar und wird von NovaStar weder unterstützt noch gesponsert. NovaStar ist eine Marke ihres Inhabers.';

  @override
  String get attributionNovaMac =>
      'Nach dem Vorbild von NovaMac (Mikhail Nosachev, MIT-Lizenz).';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get copyright => '© 2026 Valentin Burkhardt. MIT-Lizenz.';

  @override
  String get commandSetBrightness => 'Helligkeit';

  @override
  String get commandLoadPreset => 'Preset laden';

  @override
  String get commandBlackScreen => 'Schwarzbild';

  @override
  String get commandFreeze => 'Standbild';

  @override
  String get commandTestPattern => 'Testbild';

  @override
  String get commandEndTestPattern => 'Testbild beenden';

  @override
  String get commandReadDeviceId => 'Geräte-ID lesen';

  @override
  String get commandDiscoverLedControllers => 'LED-Controller suchen';

  @override
  String get commandConnect => 'Verbinden';

  @override
  String get commandDisconnect => 'Trennen';

  @override
  String get commandChooseTransport => 'Übertragungsweg wählen';

  @override
  String get commandUpdateScreenLayout => 'Bildschirm-Layout aktualisieren';

  @override
  String get commandChangeLevel => 'Stufe wechseln';

  @override
  String get commandArm => 'Live-Modus scharf schalten';

  @override
  String get commandEndLive => 'Live-Modus beenden';

  @override
  String get commandUpdateCabinetLibrary => 'Cabinet-Bibliothek aktualisieren';

  @override
  String get parameterPercent => 'Helligkeit';

  @override
  String get parameterNumber => 'Preset';

  @override
  String get parameterOn => 'Ein';

  @override
  String get parameterPattern => 'Muster';

  @override
  String get parameterEndpoint => 'Endpunkt';

  @override
  String get parameterTransport => 'Übertragungsweg';

  @override
  String get parameterLevel => 'Stufe';

  @override
  String get testPatternRed => 'Rot';

  @override
  String get testPatternGreen => 'Grün';

  @override
  String get testPatternBlue => 'Blau';

  @override
  String get testPatternWhite => 'Weiß';

  @override
  String get testPatternHorizontal => 'Horizontale Linien';

  @override
  String get testPatternVertical => 'Vertikale Linien';

  @override
  String get testPatternDiagonal => 'Diagonale Linien';

  @override
  String get testPatternGrayscale => 'Graustufen';

  @override
  String get testPatternAgeing => 'Alterungstest';

  @override
  String get transportTcp => 'Netzwerk (TCP)';

  @override
  String get transportSerial => 'USB seriell';

  @override
  String get transportWeb => 'Web-API';

  @override
  String get errorTimeout =>
      'Der LED-Controller hat nicht rechtzeitig geantwortet.';

  @override
  String get errorConnectionClosed =>
      'Die Verbindung zum LED-Controller ist getrennt.';

  @override
  String errorRejected(String ack) {
    return 'Der LED-Controller hat die Anfrage abgelehnt (Code $ack).';
  }

  @override
  String get errorNotConnected => 'Nicht mit dem LED-Controller verbunden.';

  @override
  String errorInvalidInput(String parameter) {
    return 'Ungültiger Wert für $parameter.';
  }

  @override
  String get errorInvalidResponse =>
      'Der LED-Controller hat eine ungültige Antwort gesendet.';

  @override
  String get errorSuperseded => 'Durch einen neueren Wert ersetzt.';

  @override
  String get errorUnknown => 'Ein Fehler ist aufgetreten.';

  @override
  String get addLedController => 'LED-Controller hinzufügen';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldHost => 'IP-Adresse oder Hostname';

  @override
  String get fieldPort => 'TCP-Port';

  @override
  String get fieldPortHint => '5200 (NovaMac) oder 15200 (offizielle Doku)';

  @override
  String get add => 'Hinzufügen';

  @override
  String get remove => 'Entfernen';

  @override
  String get errorHost => 'IP-Adresse oder Hostnamen eingeben.';

  @override
  String get errorPort => 'Port von 1 bis 65535 eingeben.';

  @override
  String get modelUnknown => 'Modell nach dem Verbinden bekannt';

  @override
  String modelOutputs(String model, int outputs) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: '$outputs Ausgänge',
      one: '1 Ausgang',
    );
    return '$model, $_temp0';
  }

  @override
  String get endpointDemo => 'Demo im Speicher';

  @override
  String get errorDuplicate => 'Dieser LED-Controller ist schon in der Liste.';

  @override
  String modelUnknownIds(String hardware, String family) {
    return 'Unbekanntes Modell ($hardware-$family)';
  }

  @override
  String get modelError => 'Modell nicht gelesen. Zum erneuten Versuch tippen.';

  @override
  String get projectReadOnly =>
      'Änderungen an diesem Projekt werden nicht gespeichert: Es stammt von einer neueren Version von Supernova, oder seine Datei ließ sich nicht öffnen.';

  @override
  String get projectNotSaved => 'Nicht gespeichert';

  @override
  String get diagnostics => 'Diagnose';

  @override
  String get crashLocalOnly =>
      'Absturzberichte bleiben auf diesem Gerät; es wird nichts gesendet.';

  @override
  String get log => 'Protokoll';

  @override
  String get exportLog => 'Protokoll exportieren';

  @override
  String get noLogEntries => 'Noch keine Protokolleinträge.';

  @override
  String get capture => 'Mitschnitt';

  @override
  String get exportCapture => 'Mitschnitt exportieren';

  @override
  String get noFrames =>
      'Noch keine Frames; sie werden aufgezeichnet, solange diese Ansicht offen ist.';

  @override
  String get noResponse => 'keine Antwort';

  @override
  String crashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absturzberichte',
      one: '1 Absturzbericht',
      zero: 'Keine Absturzberichte',
    );
    return '$_temp0';
  }

  @override
  String get settingsUpdates => 'Updates';

  @override
  String get updatesAtStart =>
      'Beim Start nach einer neuen Version suchen (fragt GitHub; standardmäßig aus)';

  @override
  String get off => 'Aus';

  @override
  String get on => 'Ein';

  @override
  String get checkNow => 'Jetzt prüfen';

  @override
  String get checking => 'Wird geprüft …';

  @override
  String get upToDate => 'Supernova ist aktuell.';

  @override
  String updateAvailable(String version, String url) {
    return 'Supernova $version ist verfügbar: $url';
  }

  @override
  String get updateUnknown => 'Updates konnten nicht geprüft werden.';

  @override
  String updateShort(String version) {
    return 'Update $version';
  }

  @override
  String get settingsLevel => 'Stufe';
}
