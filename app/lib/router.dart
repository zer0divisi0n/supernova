import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'section.dart';
import 'sections/coming_soon.dart';
import 'sections/led_controllers.dart';
import 'sections/screens.dart';
import 'sections/settings_page.dart';
import 'shell/shell.dart';

Widget _page(Section section) => switch (section) {
  Section.ledControllers => const LedControllersPage(),
  Section.screens => const ScreensPage(),
  Section.settings => const SettingsPage(),
  // Groups (#34), Cabinet Library (#35) and Journal (#50) follow.
  Section.groups ||
  Section.cabinetLibrary ||
  Section.journal => ComingSoon(section: section),
};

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
                builder: (context, state) => _page(section),
              ),
            ],
          ),
      ],
    ),
  ],
);
