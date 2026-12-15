// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Level the app currently shows. PIN prompts follow in #32.

@ProviderFor(CurrentLevel)
final currentLevelProvider = CurrentLevelProvider._();

/// The Level the app currently shows. PIN prompts follow in #32.
final class CurrentLevelProvider
    extends $NotifierProvider<CurrentLevel, Level> {
  /// The Level the app currently shows. PIN prompts follow in #32.
  CurrentLevelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentLevelProvider',
        isAutoDispose: true,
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

String _$currentLevelHash() => r'525b8198afa51938207dc616cfac1235a35609ba';

/// The Level the app currently shows. PIN prompts follow in #32.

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
