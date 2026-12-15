import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supernova_core/supernova_core.dart';

part 'settings.g.dart';

/// Languages the app ships; English is the default and the fallback.
const supportedLanguages = [Locale('en'), Locale('de')];

/// The language chosen in settings, saved in the Project.
@Riverpod(keepAlive: true)
class AppLanguage extends _$AppLanguage {
  @override
  Locale build() {
    final code = ref.watch(projectProvider.select((p) => p.settings.language));
    return supportedLanguages.firstWhere(
      (locale) => locale.languageCode == code,
      orElse: () => supportedLanguages.first,
    );
  }

  void change(Locale locale) {
    final settings = ref.read(projectProvider).settings;
    ref.read(projectProvider.notifier).changeSettings((
      language: locale.languageCode,
      darkTheme: settings.darkTheme,
    ));
  }
}

/// Dark theme by default, light optional; saved in the Project.
@Riverpod(keepAlive: true)
class DarkMode extends _$DarkMode {
  @override
  bool build() =>
      ref.watch(projectProvider.select((p) => p.settings.darkTheme));

  void change({required bool dark}) {
    final settings = ref.read(projectProvider).settings;
    ref.read(projectProvider.notifier).changeSettings((
      language: settings.language,
      darkTheme: dark,
    ));
  }
}
