import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'l10n/generated/app_localizations.dart';

/// The sections of the app, in navigation order.
enum Section {
  ledControllers('/led-controllers', FLucideIcons.radioTower),
  screens('/screens', FLucideIcons.monitor),
  groups('/groups', FLucideIcons.layoutGrid),
  cabinetLibrary('/cabinet-library', FLucideIcons.library),
  journal('/journal', FLucideIcons.history),
  settings('/settings', FLucideIcons.settings);

  const Section(this.path, this.icon);

  final String path;
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    ledControllers => l10n.sectionLedControllers,
    screens => l10n.sectionScreens,
    groups => l10n.sectionGroups,
    cabinetLibrary => l10n.sectionCabinetLibrary,
    journal => l10n.sectionJournal,
    settings => l10n.sectionSettings,
  };
}
