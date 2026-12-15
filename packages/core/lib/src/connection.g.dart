// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The register connection to one LED Controller, built from its Endpoint
/// and closed on dispose. TCP runs in its own isolate; the in-memory demo
/// stays in the current one. Tests override it with a Capture replay (#30).

@ProviderFor(registerConnection)
final registerConnectionProvider = RegisterConnectionFamily._();

/// The register connection to one LED Controller, built from its Endpoint
/// and closed on dispose. TCP runs in its own isolate; the in-memory demo
/// stays in the current one. Tests override it with a Capture replay (#30).

final class RegisterConnectionProvider
    extends
        $FunctionalProvider<
          RegisterConnection,
          RegisterConnection,
          RegisterConnection
        >
    with $Provider<RegisterConnection> {
  /// The register connection to one LED Controller, built from its Endpoint
  /// and closed on dispose. TCP runs in its own isolate; the in-memory demo
  /// stays in the current one. Tests override it with a Capture replay (#30).
  RegisterConnectionProvider._({
    required RegisterConnectionFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'registerConnectionProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$registerConnectionHash();

  @override
  String toString() {
    return r'registerConnectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<RegisterConnection> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RegisterConnection create(Ref ref) {
    final argument = this.argument as String;
    return registerConnection(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RegisterConnection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RegisterConnection>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RegisterConnectionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$registerConnectionHash() =>
    r'641d9a06a172007fa61bc7e9a495db7636893208';

/// The register connection to one LED Controller, built from its Endpoint
/// and closed on dispose. TCP runs in its own isolate; the in-memory demo
/// stays in the current one. Tests override it with a Capture replay (#30).

final class RegisterConnectionFamily extends $Family
    with $FunctionalFamilyOverride<RegisterConnection, String> {
  RegisterConnectionFamily._()
    : super(
        retry: noRetry,
        name: r'registerConnectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The register connection to one LED Controller, built from its Endpoint
  /// and closed on dispose. TCP runs in its own isolate; the in-memory demo
  /// stays in the current one. Tests override it with a Capture replay (#30).

  RegisterConnectionProvider call(String ledControllerId) =>
      RegisterConnectionProvider._(argument: ledControllerId, from: this);

  @override
  String toString() => r'registerConnectionProvider';
}

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.

@ProviderFor(LedControllerConnection)
final ledControllerConnectionProvider = LedControllerConnectionFamily._();

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.
final class LedControllerConnectionProvider
    extends $NotifierProvider<LedControllerConnection, ConnectionState> {
  /// Connection state of one LED Controller, driven by [transition]. Kept
  /// alive so monitoring runs whether or not a view watches it.
  LedControllerConnectionProvider._({
    required LedControllerConnectionFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'ledControllerConnectionProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ledControllerConnectionHash();

  @override
  String toString() {
    return r'ledControllerConnectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LedControllerConnection create() => LedControllerConnection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LedControllerConnectionProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ledControllerConnectionHash() =>
    r'4222a2ae2854debb45e14f8e5af0abdd7caea4d4';

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.

final class LedControllerConnectionFamily extends $Family
    with
        $ClassFamilyOverride<
          LedControllerConnection,
          ConnectionState,
          ConnectionState,
          ConnectionState,
          String
        > {
  LedControllerConnectionFamily._()
    : super(
        retry: noRetry,
        name: r'ledControllerConnectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Connection state of one LED Controller, driven by [transition]. Kept
  /// alive so monitoring runs whether or not a view watches it.

  LedControllerConnectionProvider call(String ledControllerId) =>
      LedControllerConnectionProvider._(argument: ledControllerId, from: this);

  @override
  String toString() => r'ledControllerConnectionProvider';
}

/// Connection state of one LED Controller, driven by [transition]. Kept
/// alive so monitoring runs whether or not a view watches it.

abstract class _$LedControllerConnection extends $Notifier<ConnectionState> {
  late final _$args = ref.$arg as String;
  String get ledControllerId => _$args;

  ConnectionState build(String ledControllerId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ConnectionState, ConnectionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ConnectionState, ConnectionState>,
              ConnectionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
