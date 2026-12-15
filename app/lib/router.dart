import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'sections/cabinet_library.dart';
import 'sections/groups.dart';
import 'sections/journal.dart';
import 'sections/led_controllers.dart';
import 'sections/screens.dart';
import 'sections/settings_page.dart';
import 'shell/shell.dart';

/// The sections of the app, in navigation order.
enum Section {
  ledControllers('/led-controllers'),
  screens('/screens'),
  groups('/groups'),
  cabinetLibrary('/cabinet-library'),
  journal('/journal'),
  settings('/settings');

  const Section(this.path);

  final String path;

  Widget page() => switch (this) {
    ledControllers => const LedControllersPage(),
    screens => const ScreensPage(),
    groups => const GroupsPage(),
    cabinetLibrary => const CabinetLibraryPage(),
    journal => const JournalPage(),
    settings => const SettingsPage(),
  };
}

GoRouter createRouter() => GoRouter(
  initialLocation: Section.ledControllers.path,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigation) => Shell(navigation: navigation),
      branches: [
        for (final section in Section.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: section.path,
                builder: (context, state) => section.page(),
              ),
            ],
          ),
      ],
    ),
  ],
);
