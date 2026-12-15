import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings.g.dart';

/// Languages the app ships; English is the default and the fallback.
const supportedLanguages = [Locale('en'), Locale('de')];

/// The language chosen in settings.
///
/// shortcut: not persisted yet; the Project store follows with #52.
@Riverpod(keepAlive: true)
class AppLanguage extends _$AppLanguage {
  @override
  Locale build() => supportedLanguages.first;

  void change(Locale locale) => state = locale;
}

/// Dark theme by default, light optional.
@Riverpod(keepAlive: true)
class DarkMode extends _$DarkMode {
  @override
  bool build() => true;

  void change({required bool dark}) => state = dark;
}
