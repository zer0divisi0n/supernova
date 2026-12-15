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
  String get sectionScreens => 'Screens';

  @override
  String get sectionGroups => 'Groups';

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
}
