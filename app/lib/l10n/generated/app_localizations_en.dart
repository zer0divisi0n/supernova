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
  String get settingsAbout => 'About Supernova';

  @override
  String get independenceNotice =>
      'Supernova is an independent project. It is not affiliated with, endorsed by or sponsored by NovaStar. NovaStar is a trademark of its owner.';

  @override
  String get attributionNovaMac =>
      'Modelled on NovaMac by Mikhail Nosachev (MIT).';

  @override
  String get licenses => 'Licenses';

  @override
  String get copyright => '© 2026 Valentin Burkhardt. MIT License.';

  @override
  String get commandSetBrightness => 'Brightness';

  @override
  String get commandLoadPreset => 'Load Preset';

  @override
  String get commandBlackScreen => 'Black screen';

  @override
  String get commandFreeze => 'Freeze';

  @override
  String get commandTestPattern => 'Test pattern';

  @override
  String get commandEndTestPattern => 'End test pattern';

  @override
  String get commandReadDeviceId => 'Read device ID';

  @override
  String get commandDiscoverLedControllers => 'Discover LED Controllers';

  @override
  String get commandConnect => 'Connect';

  @override
  String get commandDisconnect => 'Disconnect';

  @override
  String get commandChooseTransport => 'Choose transport';

  @override
  String get commandUpdateScreenLayout => 'Update Screen Layout';

  @override
  String get commandChangeLevel => 'Change Level';

  @override
  String get commandArm => 'Arm Live Mode';

  @override
  String get commandEndLive => 'End Live Mode';

  @override
  String get commandUpdateCabinetLibrary => 'Update Cabinet Library';

  @override
  String get parameterPercent => 'Brightness';

  @override
  String get parameterNumber => 'Preset';

  @override
  String get parameterOn => 'On';

  @override
  String get parameterPattern => 'Pattern';

  @override
  String get parameterEndpoint => 'Endpoint';

  @override
  String get parameterTransport => 'Transport';

  @override
  String get parameterLevel => 'Level';

  @override
  String get testPatternRed => 'Red';

  @override
  String get testPatternGreen => 'Green';

  @override
  String get testPatternBlue => 'Blue';

  @override
  String get testPatternWhite => 'White';

  @override
  String get testPatternHorizontal => 'Horizontal lines';

  @override
  String get testPatternVertical => 'Vertical lines';

  @override
  String get testPatternDiagonal => 'Diagonal lines';

  @override
  String get testPatternGrayscale => 'Grayscale';

  @override
  String get testPatternAgeing => 'Ageing';

  @override
  String get transportTcp => 'Network (TCP)';

  @override
  String get transportSerial => 'USB serial';

  @override
  String get transportWeb => 'Web API';

  @override
  String get errorTimeout => 'The LED Controller did not answer in time.';

  @override
  String get errorConnectionClosed =>
      'The connection to the LED Controller is closed.';

  @override
  String errorRejected(String ack) {
    return 'The LED Controller rejected the request (code $ack).';
  }

  @override
  String get errorNotConnected => 'Not connected to the LED Controller.';

  @override
  String errorInvalidInput(String parameter) {
    return 'Invalid value for $parameter.';
  }

  @override
  String get errorInvalidResponse =>
      'The LED Controller sent an invalid response.';

  @override
  String get errorSuperseded => 'Replaced by a newer value.';

  @override
  String get errorUnknown => 'Something went wrong.';

  @override
  String get addLedController => 'Add LED Controller';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldHost => 'IP address or host name';

  @override
  String get fieldPort => 'TCP port';

  @override
  String get fieldPortHint => '5200 (NovaMac) or 15200 (official docs)';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get errorHost => 'Enter an IP address or host name.';

  @override
  String get errorPort => 'Enter a port from 1 to 65535.';

  @override
  String get modelUnknown => 'Model known after connecting';

  @override
  String modelOutputs(String model, int outputs) {
    String _temp0 = intl.Intl.pluralLogic(
      outputs,
      locale: localeName,
      other: '$outputs Outputs',
      one: '1 Output',
    );
    return '$model, $_temp0';
  }

  @override
  String get endpointDemo => 'in-memory demo';

  @override
  String get errorDuplicate => 'This LED Controller is already listed.';

  @override
  String modelUnknownIds(String hardware, String family) {
    return 'Unknown model ($hardware-$family)';
  }

  @override
  String get modelError => 'Model not read. Tap to try again.';

  @override
  String get projectReadOnly =>
      'Changes to this Project are not saved: it was saved by a newer version of Supernova, or its file could not be opened.';

  @override
  String get projectNotSaved => 'Not saved';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get crashLocalOnly =>
      'Crash reports stay on this device; nothing is sent.';

  @override
  String get log => 'Log';

  @override
  String get exportLog => 'Export log';

  @override
  String get noLogEntries => 'No log entries yet.';

  @override
  String get capture => 'Capture';

  @override
  String get exportCapture => 'Export Capture';

  @override
  String get noFrames =>
      'No frames yet; they are recorded while this view is open.';

  @override
  String get noResponse => 'no response';

  @override
  String crashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count crash reports',
      one: '1 crash report',
      zero: 'No crash reports',
    );
    return '$_temp0';
  }

  @override
  String get settingsUpdates => 'Updates';

  @override
  String get updatesAtStart =>
      'Check for a new version at start (asks GitHub; off by default)';

  @override
  String get off => 'Off';

  @override
  String get on => 'On';

  @override
  String get checkNow => 'Check now';

  @override
  String get checking => 'Checking…';

  @override
  String get upToDate => 'Supernova is up to date.';

  @override
  String updateAvailable(String version, String url) {
    return 'Supernova $version is available: $url';
  }

  @override
  String get updateUnknown => 'Could not check for updates.';

  @override
  String updateShort(String version) {
    return 'Update $version';
  }

  @override
  String get settingsLevel => 'Level';
}
