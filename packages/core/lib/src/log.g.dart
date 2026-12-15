// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app overrides this with its [FileLogSink].

@ProviderFor(logSink)
final logSinkProvider = LogSinkProvider._();

/// The app overrides this with its [FileLogSink].

final class LogSinkProvider
    extends $FunctionalProvider<LogSink?, LogSink?, LogSink?>
    with $Provider<LogSink?> {
  /// The app overrides this with its [FileLogSink].
  LogSinkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logSinkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logSinkHash();

  @$internal
  @override
  $ProviderElement<LogSink?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LogSink? create(Ref ref) {
    return logSink(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogSink? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogSink?>(value),
    );
  }
}

String _$logSinkHash() => r'53e9b0dd93357cec694b7ab57339f691280574e3';

/// The newest [logLimit] entries.

@ProviderFor(Log)
final logProvider = LogProvider._();

/// The newest [logLimit] entries.
final class LogProvider extends $NotifierProvider<Log, List<LogEntry>> {
  /// The newest [logLimit] entries.
  LogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logHash();

  @$internal
  @override
  Log create() => Log();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LogEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LogEntry>>(value),
    );
  }
}

String _$logHash() => r'ee905933f1d885eff2611ca02f0ca4e7ea2139d5';

/// The newest [logLimit] entries.

abstract class _$Log extends $Notifier<List<LogEntry>> {
  List<LogEntry> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<LogEntry>, List<LogEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<LogEntry>, List<LogEntry>>,
              List<LogEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
