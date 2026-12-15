import 'dart:async';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'log.dart';
import 'model.dart';
import 'project_file.dart';

part 'project_store.g.dart';

/// Where the Project file lives. The content is read when the store is
/// opened, so providers can use it synchronously.
abstract interface class ProjectStore {
  /// The file content when opened; null if there is none.
  String? get content;

  Future<void> save(String json);

  /// Keeps a broken file under another name instead of overwriting it.
  Future<void> setAside();
}

/// In memory; for tests and until the app opens its file store.
final class MemoryProjectStore implements ProjectStore {
  MemoryProjectStore([this.content]);

  @override
  String? content;

  var setAsideCalls = 0;

  @override
  Future<void> save(String json) async => content = json;

  @override
  Future<void> setAside() async {
    setAsideCalls++;
    content = null;
  }
}

/// A Project file on disk, written atomically (temp file, then rename).
final class FileProjectStore implements ProjectStore {
  FileProjectStore._(this._file, this.content);

  static Future<FileProjectStore> open(File file) async {
    if (!await file.exists()) return FileProjectStore._(file, null);
    try {
      return FileProjectStore._(file, await file.readAsString());
    } on FileSystemException {
      // Unreadable (e.g. not UTF-8): an empty content counts as a broken
      // file, which is then set aside.
      return FileProjectStore._(file, '');
    }
  }

  final File _file;

  @override
  String? content;

  @override
  Future<void> save(String json) async {
    final temp = File('${_file.path}.tmp');
    await temp.writeAsString(json, flush: true);
    await temp.rename(_file.path);
    content = json;
  }

  @override
  Future<void> setAside() async {
    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
      RegExp('[:.]'),
      '-',
    );
    if (await _file.exists()) await _file.rename('${_file.path}.broken-$stamp');
    content = null;
  }
}

/// Used when the Project folder cannot be opened: nothing is saved, and the
/// Project is read only so the user is warned.
final class UnavailableProjectStore implements ProjectStore {
  const UnavailableProjectStore();

  @override
  String? get content => null;

  @override
  Future<void> save(String json) async {}

  @override
  Future<void> setAside() async {}
}

/// The app overrides this with its [FileProjectStore].
@Riverpod(keepAlive: true)
ProjectStore projectStore(Ref ref) => MemoryProjectStore();

/// The Project: loaded from the store, saved after every change. A file
/// from a newer app version, an unavailable store or a broken file that
/// cannot be set aside make the Project [readOnly]: nothing is written. A
/// broken file is set aside before anything is saved.
@Riverpod(keepAlive: true, name: 'projectProvider')
class ProjectNotifier extends _$ProjectNotifier {
  var _readOnly = false;
  Future<void> _saving = Future.value();

  Log get _log => ref.read(logProvider.notifier);

  /// True if changes are not saved.
  bool get readOnly => _readOnly;

  /// Completes when every change so far is saved.
  Future<void> get saved => _saving;

  @override
  Project build() {
    final store = ref.watch(projectStoreProvider);
    if (store is UnavailableProjectStore) {
      _readOnly = true;
      _log.warning(
        'project',
        'Project folder unavailable; changes are not saved',
      );
    }
    final content = store.content;
    if (content == null) return emptyProject;
    try {
      return decodeProject(content);
    } on ProjectTooNew catch (e) {
      _readOnly = true;
      _log.warning(
        'project',
        'Project file is newer; changes are not saved',
        error: e,
      );
      return emptyProject;
    } on FormatException catch (e) {
      _log.warning('project', 'Broken Project file set aside', error: e);
      // Saves queue behind this; if the file cannot be set aside it must
      // not be overwritten.
      _saving = store.setAside().catchError((Object error) {
        _readOnly = true;
        _log.error(
          'project',
          'Broken Project file not set aside',
          error: error,
        );
      });
      return emptyProject;
    }
  }

  void changeSettings(ProjectSettings settings) =>
      _change((ledControllers: state.ledControllers, settings: settings));

  void changeLedControllers(List<LedController> ledControllers) =>
      _change((ledControllers: ledControllers, settings: state.settings));

  void _change(Project project) {
    state = project;
    if (_readOnly) return;
    final store = ref.read(projectStoreProvider);
    final json = encodeProject(project);
    // One write at a time, in order; a failed save is logged.
    _saving = _saving
        .then((_) => _readOnly ? null : store.save(json))
        .catchError((Object error) {
          _log.error('project', 'Project not saved', error: error);
        });
  }
}
