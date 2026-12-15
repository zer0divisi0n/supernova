// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language chosen in settings.
///
/// shortcut: not persisted yet; the Project store follows with #52.

@ProviderFor(AppLanguage)
final appLanguageProvider = AppLanguageProvider._();

/// The language chosen in settings.
///
/// shortcut: not persisted yet; the Project store follows with #52.
final class AppLanguageProvider extends $NotifierProvider<AppLanguage, Locale> {
  /// The language chosen in settings.
  ///
  /// shortcut: not persisted yet; the Project store follows with #52.
  AppLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLanguageHash();

  @$internal
  @override
  AppLanguage create() => AppLanguage();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$appLanguageHash() => r'7ed00f895bf9e7f7312774194be57e4de586aca2';

/// The language chosen in settings.
///
/// shortcut: not persisted yet; the Project store follows with #52.

abstract class _$AppLanguage extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Dark theme by default, light optional.

@ProviderFor(DarkMode)
final darkModeProvider = DarkModeProvider._();

/// Dark theme by default, light optional.
final class DarkModeProvider extends $NotifierProvider<DarkMode, bool> {
  /// Dark theme by default, light optional.
  DarkModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'darkModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$darkModeHash();

  @$internal
  @override
  DarkMode create() => DarkMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$darkModeHash() => r'e946135dc51bc5450ce9185c4d03fe6b2f27eca3';

/// Dark theme by default, light optional.

abstract class _$DarkMode extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
