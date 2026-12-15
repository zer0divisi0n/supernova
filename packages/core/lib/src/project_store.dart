import 'dart:async';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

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

  static Future<FileProjectStore> open(File file) async => FileProjectStore._(
    file,
    await file.exists() ? await file.readAsString() : null,
  );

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

/// The app overrides this with its [FileProjectStore].
@Riverpod(keepAlive: true)
ProjectStore projectStore(Ref ref) => MemoryProjectStore();

/// The Project: loaded from the store, saved after every change. A file
/// from a newer app version makes the Project [readOnly]; a broken file is
/// set aside and the app starts with an empty Project.
@Riverpod(keepAlive: true, name: 'projectProvider')
class ProjectNotifier extends _$ProjectNotifier {
  var _readOnly = false;
  Future<void> _saving = Future.value();

  /// True if the file must not be overwritten (newer schema version).
  bool get readOnly => _readOnly;

  /// Completes when every change so far is saved.
  Future<void> get saved => _saving;

  @override
  Project build() {
    final store = ref.watch(projectStoreProvider);
    final content = store.content;
    if (content == null) return emptyProject;
    try {
      return decodeProject(content);
    } on ProjectTooNew {
      _readOnly = true;
      return emptyProject;
    } on FormatException {
      unawaited(store.setAside());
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
    // One write at a time, in order.
    // shortcut: a failed save is dropped until diagnostics exist (#53).
    _saving = _saving.then((_) => store.save(json)).catchError((Object _) {});
  }
}
