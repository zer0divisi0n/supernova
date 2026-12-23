// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether Live Mode is armed. Always starts off (#32).
///
/// shortcut: live PIN and per-Target Arm follow with #36.

@ProviderFor(LiveMode)
final liveModeProvider = LiveModeProvider._();

/// Whether Live Mode is armed. Always starts off (#32).
///
/// shortcut: live PIN and per-Target Arm follow with #36.
final class LiveModeProvider extends $NotifierProvider<LiveMode, bool> {
  /// Whether Live Mode is armed. Always starts off (#32).
  ///
  /// shortcut: live PIN and per-Target Arm follow with #36.
  LiveModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveModeHash();

  @$internal
  @override
  LiveMode create() => LiveMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$liveModeHash() => r'2fcacead472b4614a243524c66f82fc347990f55';

/// Whether Live Mode is armed. Always starts off (#32).
///
/// shortcut: live PIN and per-Target Arm follow with #36.

abstract class _$LiveMode extends $Notifier<bool> {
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
