// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app overrides this with its [FileProjectStore].

@ProviderFor(projectStore)
final projectStoreProvider = ProjectStoreProvider._();

/// The app overrides this with its [FileProjectStore].

final class ProjectStoreProvider
    extends $FunctionalProvider<ProjectStore, ProjectStore, ProjectStore>
    with $Provider<ProjectStore> {
  /// The app overrides this with its [FileProjectStore].
  ProjectStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectStoreHash();

  @$internal
  @override
  $ProviderElement<ProjectStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProjectStore create(Ref ref) {
    return projectStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectStore>(value),
    );
  }
}

String _$projectStoreHash() => r'87464a549c4705de31530848600d4943e5f471c1';

/// The Project: loaded from the store, saved after every change. A file
/// from a newer app version makes the Project [readOnly]; a broken file is
/// set aside and the app starts with an empty Project.

@ProviderFor(ProjectNotifier)
final projectProvider = ProjectNotifierProvider._();

/// The Project: loaded from the store, saved after every change. A file
/// from a newer app version makes the Project [readOnly]; a broken file is
/// set aside and the app starts with an empty Project.
final class ProjectNotifierProvider
    extends $NotifierProvider<ProjectNotifier, Project> {
  /// The Project: loaded from the store, saved after every change. A file
  /// from a newer app version makes the Project [readOnly]; a broken file is
  /// set aside and the app starts with an empty Project.
  ProjectNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectNotifierHash();

  @$internal
  @override
  ProjectNotifier create() => ProjectNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Project value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Project>(value),
    );
  }
}

String _$projectNotifierHash() => r'a3023409921afe5bd37310594516db4152e3f2e3';

/// The Project: loaded from the store, saved after every change. A file
/// from a newer app version makes the Project [readOnly]; a broken file is
/// set aside and the app starts with an empty Project.

abstract class _$ProjectNotifier extends $Notifier<Project> {
  Project build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Project, Project>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Project, Project>,
              Project,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
