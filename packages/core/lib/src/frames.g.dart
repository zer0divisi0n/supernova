// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frames.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Frames)
final framesProvider = FramesFamily._();

final class FramesProvider
    extends $NotifierProvider<Frames, List<CaptureEntry>> {
  FramesProvider._({
    required FramesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'framesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$framesHash();

  @override
  String toString() {
    return r'framesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Frames create() => Frames();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<CaptureEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<CaptureEntry>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FramesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$framesHash() => r'1bf18e4b0c82b1dc0888aba81069e915b32e1592';

final class FramesFamily extends $Family
    with
        $ClassFamilyOverride<
          Frames,
          List<CaptureEntry>,
          List<CaptureEntry>,
          List<CaptureEntry>,
          String
        > {
  FramesFamily._()
    : super(
        retry: null,
        name: r'framesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  FramesProvider call(String ledControllerId) =>
      FramesProvider._(argument: ledControllerId, from: this);

  @override
  String toString() => r'framesProvider';
}

abstract class _$Frames extends $Notifier<List<CaptureEntry>> {
  late final _$args = ref.$arg as String;
  String get ledControllerId => _$args;

  List<CaptureEntry> build(String ledControllerId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<CaptureEntry>, List<CaptureEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<CaptureEntry>, List<CaptureEntry>>,
              List<CaptureEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
