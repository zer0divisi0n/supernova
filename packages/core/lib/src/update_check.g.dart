// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_check.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The running app's version; the app overrides it at start.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// The running app's version; the app overrides it at start.

final class AppVersionProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The running app's version; the app overrides it at start.
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return appVersion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$appVersionHash() => r'4632e79dee14c6101d6922c8b0fb1cf677f539cc';

/// How the update check loads data; tests override it.

@ProviderFor(updateFetch)
final updateFetchProvider = UpdateFetchProvider._();

/// How the update check loads data; tests override it.

final class UpdateFetchProvider extends $FunctionalProvider<Fetch, Fetch, Fetch>
    with $Provider<Fetch> {
  /// How the update check loads data; tests override it.
  UpdateFetchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateFetchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateFetchHash();

  @$internal
  @override
  $ProviderElement<Fetch> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Fetch create(Ref ref) {
    return updateFetch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Fetch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Fetch>(value),
    );
  }
}

String _$updateFetchHash() => r'161154006c13eccd4c1f972d12687ed4d4b6bbc6';

/// The last update check; null until one ran. Runs only when asked: at
/// start if the user opted in, or on "Check now".

@ProviderFor(UpdateCheck)
final updateCheckProvider = UpdateCheckProvider._();

/// The last update check; null until one ran. Runs only when asked: at
/// start if the user opted in, or on "Check now".
final class UpdateCheckProvider
    extends $NotifierProvider<UpdateCheck, AsyncValue<UpdateResult>?> {
  /// The last update check; null until one ran. Runs only when asked: at
  /// start if the user opted in, or on "Check now".
  UpdateCheckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCheckProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCheckHash();

  @$internal
  @override
  UpdateCheck create() => UpdateCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<UpdateResult>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<UpdateResult>?>(value),
    );
  }
}

String _$updateCheckHash() => r'ce200065d9abd3ea97d5cffae35be375009cad56';

/// The last update check; null until one ran. Runs only when asked: at
/// start if the user opted in, or on "Check now".

abstract class _$UpdateCheck extends $Notifier<AsyncValue<UpdateResult>?> {
  AsyncValue<UpdateResult>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<UpdateResult>?, AsyncValue<UpdateResult>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UpdateResult>?, AsyncValue<UpdateResult>?>,
              AsyncValue<UpdateResult>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
