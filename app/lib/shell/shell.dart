import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/app_localizations.dart';
import '../router.dart';
import 'header.dart';
import 'status_bar.dart';

/// Sidebar on desktop and iPad, bottom bar on phones; header with Level
/// switch and Arm button; connection status bar at the bottom.
class Shell extends StatelessWidget {
  const Shell({required this.navigation, super.key});

  final StatefulNavigationShell navigation;

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= context.theme.breakpoints.md;
    final l10n = AppLocalizations.of(context);
    final current = Section.values[navigation.currentIndex];

    if (wide) {
      return FScaffold(
        header: const AppHeader(compact: false),
        sidebar: FSidebar(
          children: [
            FSidebarGroup(
              children: [
                for (final section in Section.values)
                  FSidebarItem(
                    icon: Icon(section.icon),
                    label: Text(section.label(l10n)),
                    selected: section == current,
                    onPress: () => navigation.goBranch(section.index),
                  ),
              ],
            ),
          ],
        ),
        footer: const StatusBar(),
        child: navigation,
      );
    }
    return FScaffold(
      header: const AppHeader(compact: true),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StatusBar(),
          FBottomNavigationBar(
            index: navigation.currentIndex,
            onChange: navigation.goBranch,
            safeAreaBottom: true,
            children: [
              for (final section in Section.values)
                FBottomNavigationBarItem(
                  icon: Icon(section.icon),
                  label: Text(section.label(l10n)),
                ),
            ],
          ),
        ],
      ),
      child: navigation,
    );
  }
}

extension on Section {
  IconData get icon => switch (this) {
    Section.ledControllers => FLucideIcons.radioTower,
    Section.screens => FLucideIcons.monitor,
    Section.groups => FLucideIcons.layoutGrid,
    Section.cabinetLibrary => FLucideIcons.library,
    Section.journal => FLucideIcons.history,
    Section.settings => FLucideIcons.settings,
  };

  String label(AppLocalizations l10n) => switch (this) {
    Section.ledControllers => l10n.sectionLedControllers,
    Section.screens => l10n.sectionScreens,
    Section.groups => l10n.sectionGroups,
    Section.cabinetLibrary => l10n.sectionCabinetLibrary,
    Section.journal => l10n.sectionJournal,
    Section.settings => l10n.sectionSettings,
  };
}
