// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'controller_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The model of a connected LED Controller; null while not connected.
/// Read only; Riverpod does not retry it.

@ProviderFor(ledControllerModel)
final ledControllerModelProvider = LedControllerModelFamily._();

/// The model of a connected LED Controller; null while not connected.
/// Read only; Riverpod does not retry it.

final class LedControllerModelProvider
    extends
        $FunctionalProvider<
          AsyncValue<ControllerModel?>,
          ControllerModel?,
          FutureOr<ControllerModel?>
        >
    with $FutureModifier<ControllerModel?>, $FutureProvider<ControllerModel?> {
  /// The model of a connected LED Controller; null while not connected.
  /// Read only; Riverpod does not retry it.
  LedControllerModelProvider._({
    required LedControllerModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'ledControllerModelProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ledControllerModelHash();

  @override
  String toString() {
    return r'ledControllerModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ControllerModel?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ControllerModel?> create(Ref ref) {
    final argument = this.argument as String;
    return ledControllerModel(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LedControllerModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ledControllerModelHash() =>
    r'f3fb379eb115a888019d4a8bce4bbc0ea9c75ce2';

/// The model of a connected LED Controller; null while not connected.
/// Read only; Riverpod does not retry it.

final class LedControllerModelFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ControllerModel?>, String> {
  LedControllerModelFamily._()
    : super(
        retry: noRetry,
        name: r'ledControllerModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The model of a connected LED Controller; null while not connected.
  /// Read only; Riverpod does not retry it.

  LedControllerModelProvider call(String ledControllerId) =>
      LedControllerModelProvider._(argument: ledControllerId, from: this);

  @override
  String toString() => r'ledControllerModelProvider';
}
