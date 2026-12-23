import 'generated/app_localizations.dart';

/// The text for a translation key of the command catalog (Command labels,
/// parameter names, choices). Unknown keys come back unchanged, which a test
/// catches for every catalog entry.
///
/// shortcut: a switch over compiled getters. Downloadable language packs
/// (#38) need a map-backed AppLocalizations with runtime ICU formatting for
/// every text, not only these.
String catalogText(AppLocalizations l10n, String key) => switch (key) {
  'commandSetBrightness' => l10n.commandSetBrightness,
  'commandLoadPreset' => l10n.commandLoadPreset,
  'commandBlackScreen' => l10n.commandBlackScreen,
  'commandFreeze' => l10n.commandFreeze,
  'commandTestPattern' => l10n.commandTestPattern,
  'commandEndTestPattern' => l10n.commandEndTestPattern,
  'commandReadDeviceId' => l10n.commandReadDeviceId,
  'commandDiscoverLedControllers' => l10n.commandDiscoverLedControllers,
  'commandConnect' => l10n.commandConnect,
  'commandDisconnect' => l10n.commandDisconnect,
  'commandChooseTransport' => l10n.commandChooseTransport,
  'commandUpdateScreenLayout' => l10n.commandUpdateScreenLayout,
  'commandChangeLevel' => l10n.commandChangeLevel,
  'commandArm' => l10n.commandArm,
  'commandEndLive' => l10n.commandEndLive,
  'commandUpdateCabinetLibrary' => l10n.commandUpdateCabinetLibrary,
  'parameterPercent' => l10n.parameterPercent,
  'parameterNumber' => l10n.parameterNumber,
  'parameterOn' => l10n.parameterOn,
  'parameterPattern' => l10n.parameterPattern,
  'parameterEndpoint' => l10n.parameterEndpoint,
  'parameterTransport' => l10n.parameterTransport,
  'parameterLevel' => l10n.parameterLevel,
  'testPatternRed' => l10n.testPatternRed,
  'testPatternGreen' => l10n.testPatternGreen,
  'testPatternBlue' => l10n.testPatternBlue,
  'testPatternWhite' => l10n.testPatternWhite,
  'testPatternHorizontal' => l10n.testPatternHorizontal,
  'testPatternVertical' => l10n.testPatternVertical,
  'testPatternDiagonal' => l10n.testPatternDiagonal,
  'testPatternGrayscale' => l10n.testPatternGrayscale,
  'testPatternAgeing' => l10n.testPatternAgeing,
  'transportTcp' => l10n.transportTcp,
  'transportSerial' => l10n.transportSerial,
  'transportWeb' => l10n.transportWeb,
  'levelBasic' => l10n.levelBasic,
  'levelAdvanced' => l10n.levelAdvanced,
  'levelExpert' => l10n.levelExpert,
  _ => key,
};
