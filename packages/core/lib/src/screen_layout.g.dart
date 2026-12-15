// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_layout.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The LED Controllers of the Project.
///
/// shortcut: only the demo LED Controller until discovery (#6).

@ProviderFor(ledControllers)
final ledControllersProvider = LedControllersProvider._();

/// The LED Controllers of the Project.
///
/// shortcut: only the demo LED Controller until discovery (#6).

final class LedControllersProvider
    extends
        $FunctionalProvider<
          List<LedController>,
          List<LedController>,
          List<LedController>
        >
    with $Provider<List<LedController>> {
  /// The LED Controllers of the Project.
  ///
  /// shortcut: only the demo LED Controller until discovery (#6).
  LedControllersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ledControllersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ledControllersHash();

  @$internal
  @override
  $ProviderElement<List<LedController>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<LedController> create(Ref ref) {
    return ledControllers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LedController> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LedController>>(value),
    );
  }
}

String _$ledControllersHash() => r'fe699857d73159fca5a45f80c99628bf3f026a0b';

/// The last known Screen Layout of an LED Controller; the LED Controller
/// stays authoritative.
///
/// shortcut: demo layout only; reading it follows with #39.

@ProviderFor(screenLayout)
final screenLayoutProvider = ScreenLayoutFamily._();

/// The last known Screen Layout of an LED Controller; the LED Controller
/// stays authoritative.
///
/// shortcut: demo layout only; reading it follows with #39.

final class ScreenLayoutProvider
    extends $FunctionalProvider<List<Screen>, List<Screen>, List<Screen>>
    with $Provider<List<Screen>> {
  /// The last known Screen Layout of an LED Controller; the LED Controller
  /// stays authoritative.
  ///
  /// shortcut: demo layout only; reading it follows with #39.
  ScreenLayoutProvider._({
    required ScreenLayoutFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'screenLayoutProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$screenLayoutHash();

  @override
  String toString() {
    return r'screenLayoutProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<Screen>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Screen> create(Ref ref) {
    final argument = this.argument as String;
    return screenLayout(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Screen> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Screen>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ScreenLayoutProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$screenLayoutHash() => r'241850fca3e436b1b1e7385773bb4ed0784213cf';

/// The last known Screen Layout of an LED Controller; the LED Controller
/// stays authoritative.
///
/// shortcut: demo layout only; reading it follows with #39.

final class ScreenLayoutFamily extends $Family
    with $FunctionalFamilyOverride<List<Screen>, String> {
  ScreenLayoutFamily._()
    : super(
        retry: null,
        name: r'screenLayoutProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The last known Screen Layout of an LED Controller; the LED Controller
  /// stays authoritative.
  ///
  /// shortcut: demo layout only; reading it follows with #39.

  ScreenLayoutProvider call(String ledControllerId) =>
      ScreenLayoutProvider._(argument: ledControllerId, from: this);

  @override
  String toString() => r'screenLayoutProvider';
}
