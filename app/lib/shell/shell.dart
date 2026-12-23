import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/app_localizations.dart';
import '../section.dart';
import 'header.dart';
import 'status_bar.dart';

/// Sidebar on desktop and iPad, bottom bar on phones; header with Level
/// switch and Arm button; connection status bar at the bottom.
class Shell extends StatelessWidget {
  const Shell({required this.navigation, super.key});

  final StatefulNavigationShell navigation;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Phones get the bottom bar in portrait and landscape; tablets (from the
    // iPad mini) and desktop windows get the sidebar.
    final wide = size.width >= 600 && size.height >= 480;
    // Level switch and Arm text fit next to the title from lg on.
    final compactHeader = size.width < context.theme.breakpoints.lg;
    final l10n = AppLocalizations.of(context);
    final current = Section.values[navigation.currentIndex];

    if (wide) {
      return FScaffold(
        header: AppHeader(compact: compactHeader),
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
    // Phones: icons only, the section name in the header, Settings behind
    // the gear; six labels do not fit a phone's width.
    const phoneSections = [
      Section.ledControllers,
      Section.screens,
      Section.groups,
      Section.cabinetLibrary,
      Section.journal,
    ];
    return FScaffold(
      header: AppHeader(
        compact: true,
        title: current.label(l10n),
        onSettings: () => navigation.goBranch(Section.settings.index),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StatusBar(),
          FBottomNavigationBar(
            index: phoneSections.indexOf(current),
            onChange: (i) => navigation.goBranch(phoneSections[i].index),
            safeAreaBottom: true,
            children: [
              for (final section in phoneSections)
                FBottomNavigationBarItem(
                  icon: Icon(section.icon),
                  semanticsLabel: section.label(l10n),
                ),
            ],
          ),
        ],
      ),
      child: navigation,
    );
  }
}
