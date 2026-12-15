// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Supernova';

  @override
  String get sectionLedControllers => 'LED Controllers';

  @override
  String get sectionScreens => 'Screens';

  @override
  String get sectionGroups => 'Groups';

  @override
  String get sectionCabinetLibrary => 'Cabinet Library';

  @override
  String get sectionJournal => 'Journal';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get levelBasic => 'Basic';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelExpert => 'Expert';

  @override
  String get armLiveMode => 'Arm Live Mode';

  @override
  String get endLiveMode => 'End Live Mode';

  @override
  String get liveArmed => 'Live';

  @override
  String get armConfirmTitle => 'Arm Live Mode?';

  @override
  String get armConfirmBody =>
      'Live functions write to the LED wall immediately. Service writes are blocked while Live Mode runs.';

  @override
  String get cancel => 'Cancel';

  @override
  String typeToConfirm(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get arm => 'Arm';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connectionDisconnected => 'Disconnected';

  @override
  String connectionConnecting(int attempt) {
    return 'Connecting (attempt $attempt)';
  }

  @override
  String get connectionConnected => 'Connected';

  @override
  String connectionDegraded(int missed) {
    return 'Unstable: $missed responses missed';
  }

  @override
  String connectionLost(int seconds) {
    return 'Lost: retrying in $seconds s';
  }

  @override
  String get noLedControllers => 'No LED Controllers';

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
  String get comingSoon => 'Coming soon';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'German';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get settingsAbout => 'About';

  @override
  String get independenceNotice =>
      'Supernova is an independent project and not affiliated with NovaStar. NovaStar and its product names are trademarks of their respective owners.';

  @override
  String get attributionNovaMac =>
      'Modelled on NovaMac by Mikhail Nosachev (MIT).';

  @override
  String get licenses => 'Licenses';

  @override
  String get copyright => 'Copyright (c) 2026 Valentin Burkhardt. MIT License.';
}
