import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Supernova'**
  String get appTitle;

  /// No description provided for @sectionLedControllers.
  ///
  /// In en, this message translates to:
  /// **'LED Controllers'**
  String get sectionLedControllers;

  /// No description provided for @sectionScreens.
  ///
  /// In en, this message translates to:
  /// **'Screens'**
  String get sectionScreens;

  /// No description provided for @sectionGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get sectionGroups;

  /// No description provided for @sectionCabinetLibrary.
  ///
  /// In en, this message translates to:
  /// **'Cabinet Library'**
  String get sectionCabinetLibrary;

  /// No description provided for @sectionJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get sectionJournal;

  /// No description provided for @sectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sectionSettings;

  /// No description provided for @levelBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get levelBasic;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @levelExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get levelExpert;

  /// No description provided for @armLiveMode.
  ///
  /// In en, this message translates to:
  /// **'Arm Live Mode'**
  String get armLiveMode;

  /// No description provided for @endLiveMode.
  ///
  /// In en, this message translates to:
  /// **'End Live Mode'**
  String get endLiveMode;

  /// No description provided for @liveArmed.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveArmed;

  /// No description provided for @armConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Arm Live Mode?'**
  String get armConfirmTitle;

  /// No description provided for @armConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Live functions write to the LED wall immediately. Service writes are blocked while Live Mode runs.'**
  String get armConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @typeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String typeToConfirm(String word);

  /// No description provided for @arm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get arm;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connectionDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get connectionDisconnected;

  /// No description provided for @connectionConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting (attempt {attempt})'**
  String connectionConnecting(int attempt);

  /// No description provided for @connectionConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionConnected;

  /// No description provided for @connectionDegraded.
  ///
  /// In en, this message translates to:
  /// **'Unstable: {missed} responses missed'**
  String connectionDegraded(int missed);

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Lost: retrying in {seconds} s'**
  String connectionLost(int seconds);

  /// No description provided for @noLedControllers.
  ///
  /// In en, this message translates to:
  /// **'No LED Controllers'**
  String get noLedControllers;

  /// No description provided for @connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'{ledController}: {state}'**
  String connectionStatus(String ledController, String state);

  /// No description provided for @screenCabinets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Cabinet} other{{count} Cabinets}}'**
  String screenCabinets(int count);

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Supernova'**
  String get settingsAbout;

  /// No description provided for @independenceNotice.
  ///
  /// In en, this message translates to:
  /// **'Supernova is an independent project. It is not affiliated with, endorsed by or sponsored by NovaStar. NovaStar is a trademark of its owner.'**
  String get independenceNotice;

  /// No description provided for @attributionNovaMac.
  ///
  /// In en, this message translates to:
  /// **'Modelled on NovaMac by Mikhail Nosachev (MIT).'**
  String get attributionNovaMac;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Valentin Burkhardt. MIT License.'**
  String get copyright;

  /// No description provided for @commandSetBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get commandSetBrightness;

  /// No description provided for @commandLoadPreset.
  ///
  /// In en, this message translates to:
  /// **'Load Preset'**
  String get commandLoadPreset;

  /// No description provided for @commandBlackScreen.
  ///
  /// In en, this message translates to:
  /// **'Black screen'**
  String get commandBlackScreen;

  /// No description provided for @commandFreeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze'**
  String get commandFreeze;

  /// No description provided for @commandTestPattern.
  ///
  /// In en, this message translates to:
  /// **'Test pattern'**
  String get commandTestPattern;

  /// No description provided for @commandEndTestPattern.
  ///
  /// In en, this message translates to:
  /// **'End test pattern'**
  String get commandEndTestPattern;

  /// No description provided for @commandReadDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Read device ID'**
  String get commandReadDeviceId;

  /// No description provided for @commandDiscoverLedControllers.
  ///
  /// In en, this message translates to:
  /// **'Discover LED Controllers'**
  String get commandDiscoverLedControllers;

  /// No description provided for @commandConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get commandConnect;

  /// No description provided for @commandDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get commandDisconnect;

  /// No description provided for @commandChooseTransport.
  ///
  /// In en, this message translates to:
  /// **'Choose transport'**
  String get commandChooseTransport;

  /// No description provided for @commandUpdateScreenLayout.
  ///
  /// In en, this message translates to:
  /// **'Update Screen Layout'**
  String get commandUpdateScreenLayout;

  /// No description provided for @commandChangeLevel.
  ///
  /// In en, this message translates to:
  /// **'Change Level'**
  String get commandChangeLevel;

  /// No description provided for @commandArm.
  ///
  /// In en, this message translates to:
  /// **'Arm Live Mode'**
  String get commandArm;

  /// No description provided for @commandEndLive.
  ///
  /// In en, this message translates to:
  /// **'End Live Mode'**
  String get commandEndLive;

  /// No description provided for @commandUpdateCabinetLibrary.
  ///
  /// In en, this message translates to:
  /// **'Update Cabinet Library'**
  String get commandUpdateCabinetLibrary;

  /// No description provided for @parameterPercent.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get parameterPercent;

  /// No description provided for @parameterNumber.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get parameterNumber;

  /// No description provided for @parameterOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get parameterOn;

  /// No description provided for @parameterPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get parameterPattern;

  /// No description provided for @parameterEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get parameterEndpoint;

  /// No description provided for @parameterTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get parameterTransport;

  /// No description provided for @parameterLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get parameterLevel;

  /// No description provided for @testPatternRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get testPatternRed;

  /// No description provided for @testPatternGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get testPatternGreen;

  /// No description provided for @testPatternBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get testPatternBlue;

  /// No description provided for @testPatternWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get testPatternWhite;

  /// No description provided for @testPatternHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal lines'**
  String get testPatternHorizontal;

  /// No description provided for @testPatternVertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical lines'**
  String get testPatternVertical;

  /// No description provided for @testPatternDiagonal.
  ///
  /// In en, this message translates to:
  /// **'Diagonal lines'**
  String get testPatternDiagonal;

  /// No description provided for @testPatternGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get testPatternGrayscale;

  /// No description provided for @testPatternAgeing.
  ///
  /// In en, this message translates to:
  /// **'Ageing'**
  String get testPatternAgeing;

  /// No description provided for @transportTcp.
  ///
  /// In en, this message translates to:
  /// **'Network (TCP)'**
  String get transportTcp;

  /// No description provided for @transportSerial.
  ///
  /// In en, this message translates to:
  /// **'USB serial'**
  String get transportSerial;

  /// No description provided for @transportWeb.
  ///
  /// In en, this message translates to:
  /// **'Web API'**
  String get transportWeb;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The LED Controller did not answer in time.'**
  String get errorTimeout;

  /// No description provided for @errorConnectionClosed.
  ///
  /// In en, this message translates to:
  /// **'The connection to the LED Controller is closed.'**
  String get errorConnectionClosed;

  /// No description provided for @errorRejected.
  ///
  /// In en, this message translates to:
  /// **'The LED Controller rejected the request (code {ack}).'**
  String errorRejected(String ack);

  /// No description provided for @errorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the LED Controller.'**
  String get errorNotConnected;

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid value for {parameter}.'**
  String errorInvalidInput(String parameter);

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The LED Controller sent an invalid response.'**
  String get errorInvalidResponse;

  /// No description provided for @errorSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Replaced by a newer value.'**
  String get errorSuperseded;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorUnknown;

  /// No description provided for @addLedController.
  ///
  /// In en, this message translates to:
  /// **'Add LED Controller'**
  String get addLedController;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldHost.
  ///
  /// In en, this message translates to:
  /// **'IP address or host name'**
  String get fieldHost;

  /// No description provided for @fieldPort.
  ///
  /// In en, this message translates to:
  /// **'TCP port'**
  String get fieldPort;

  /// No description provided for @fieldPortHint.
  ///
  /// In en, this message translates to:
  /// **'5200 (NovaMac) or 15200 (official docs)'**
  String get fieldPortHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @errorHost.
  ///
  /// In en, this message translates to:
  /// **'Enter an IP address or host name.'**
  String get errorHost;

  /// No description provided for @errorPort.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1 to 65535.'**
  String get errorPort;

  /// No description provided for @modelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Model known after connecting'**
  String get modelUnknown;

  /// No description provided for @modelOutputs.
  ///
  /// In en, this message translates to:
  /// **'{model}, {outputs, plural, =1{1 Output} other{{outputs} Outputs}}'**
  String modelOutputs(String model, int outputs);

  /// No description provided for @endpointDemo.
  ///
  /// In en, this message translates to:
  /// **'in-memory demo'**
  String get endpointDemo;

  /// No description provided for @errorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This LED Controller is already listed.'**
  String get errorDuplicate;

  /// No description provided for @modelUnknownIds.
  ///
  /// In en, this message translates to:
  /// **'Unknown model ({hardware}-{family})'**
  String modelUnknownIds(String hardware, String family);

  /// No description provided for @modelError.
  ///
  /// In en, this message translates to:
  /// **'Model not read. Tap to try again.'**
  String get modelError;

  /// No description provided for @projectReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Changes to this Project are not saved: it was saved by a newer version of Supernova, or its file could not be opened.'**
  String get projectReadOnly;

  /// No description provided for @projectNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get projectNotSaved;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @crashLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Crash reports stay on this device; nothing is sent.'**
  String get crashLocalOnly;

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @exportLog.
  ///
  /// In en, this message translates to:
  /// **'Export log'**
  String get exportLog;

  /// No description provided for @noLogEntries.
  ///
  /// In en, this message translates to:
  /// **'No log entries yet.'**
  String get noLogEntries;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @exportCapture.
  ///
  /// In en, this message translates to:
  /// **'Export Capture'**
  String get exportCapture;

  /// No description provided for @noFrames.
  ///
  /// In en, this message translates to:
  /// **'No frames yet; they are recorded while this view is open.'**
  String get noFrames;

  /// No description provided for @noResponse.
  ///
  /// In en, this message translates to:
  /// **'no response'**
  String get noResponse;

  /// No description provided for @crashCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No crash reports} =1{1 crash report} other{{count} crash reports}}'**
  String crashCount(int count);

  /// No description provided for @settingsUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get settingsUpdates;

  /// No description provided for @updatesAtStart.
  ///
  /// In en, this message translates to:
  /// **'Check for a new version at start (asks GitHub; off by default)'**
  String get updatesAtStart;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Supernova is up to date.'**
  String get upToDate;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Supernova {version} is available: {url}'**
  String updateAvailable(String version, String url);

  /// No description provided for @updateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates.'**
  String get updateUnknown;

  /// No description provided for @updateShort.
  ///
  /// In en, this message translates to:
  /// **'Update {version}'**
  String updateShort(String version);

  /// No description provided for @settingsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get settingsLevel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
