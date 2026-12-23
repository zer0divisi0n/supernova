// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Level the app currently shows. PIN prompts follow in #32. Kept alive:
/// the Level must not reset when no view watches it.

@ProviderFor(CurrentLevel)
final currentLevelProvider = CurrentLevelProvider._();

/// The Level the app currently shows. PIN prompts follow in #32. Kept alive:
/// the Level must not reset when no view watches it.
final class CurrentLevelProvider
    extends $NotifierProvider<CurrentLevel, Level> {
  /// The Level the app currently shows. PIN prompts follow in #32. Kept alive:
  /// the Level must not reset when no view watches it.
  CurrentLevelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentLevelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentLevelHash();

  @$internal
  @override
  CurrentLevel create() => CurrentLevel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Level value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Level>(value),
    );
  }
}

String _$currentLevelHash() => r'b9a13461f4b2421c2a18d28bfd43cf11e13fde11';

/// The Level the app currently shows. PIN prompts follow in #32. Kept alive:
/// the Level must not reset when no view watches it.

abstract class _$CurrentLevel extends $Notifier<Level> {
  Level build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Level, Level>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Level, Level>,
              Level,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
