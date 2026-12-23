import 'dart:io';

import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

const _stage = TcpEndpoint('192.168.0.10', 5200);

ProviderContainer _container(ProjectStore store) => ProviderContainer.test(
  overrides: [projectStoreProvider.overrideWithValue(store)],
);

void main() {
  group('saved LED Controllers', () {
    test('adding saves, and a new start restores them', () async {
      final store = MemoryProjectStore();
      final first = _container(store);

      first
          .read(ledControllersProvider.notifier)
          .add(name: 'Stage left', endpoint: _stage);
      await first.read(projectProvider.notifier).saved;

      final second = _container(MemoryProjectStore(store.content));
      expect(
        [for (final c in second.read(ledControllersProvider)) c.name],
        ['Demo', 'Stage left'],
      );
    });

    test('removing saves', () async {
      final store = MemoryProjectStore();
      final container = _container(store);
      final ledControllers = container.read(ledControllersProvider.notifier);
      final id = ledControllers.add(name: 'Stage left', endpoint: _stage);

      ledControllers.remove(id);
      await container.read(projectProvider.notifier).saved;

      expect(decodeProject(store.content!).ledControllers, isEmpty);
    });

    test('settings are saved', () async {
      final store = MemoryProjectStore();
      final container = _container(store);

      container
          .read(projectProvider.notifier)
          .changeSettings(
            const ProjectSettings(language: 'de', darkTheme: false),
          );
      await container.read(projectProvider.notifier).saved;

      expect(
        decodeProject(store.content!).settings,
        const ProjectSettings(language: 'de', darkTheme: false),
      );
    });

    test('a file from a newer app version is never overwritten', () async {
      const newer = '{"schemaVersion": 99}';
      final store = MemoryProjectStore(newer);
      final container = _container(store);

      container
          .read(ledControllersProvider.notifier)
          .add(name: 'Stage left', endpoint: _stage);
      await container.read(projectProvider.notifier).saved;

      expect(store.content, newer);
      expect(container.read(projectProvider.notifier).readOnly, isTrue);
    });

    test('a broken file is set aside and the app starts empty', () {
      final store = MemoryProjectStore('{ broken');
      final container = _container(store);

      expect(container.read(ledControllersProvider), [demoLedController]);
      expect(store.setAsideCalls, 1);
    });
  });

  group('file store', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('project'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('a missing file has no content', () async {
      final store = await FileProjectStore.open(File('${dir.path}/p.json'));

      expect(store.content, isNull);
    });

    test('saves atomically and reopens with the content', () async {
      final file = File('${dir.path}/p.json');
      final store = await FileProjectStore.open(file);

      await store.save('{"a": 1}');
      await store.save('{"a": 2}');
      final reopened = await FileProjectStore.open(file);

      expect(reopened.content, '{"a": 2}');
      expect(dir.listSync().map((e) => e.uri.pathSegments.last), ['p.json']);
    });

    test('sets a broken file aside instead of deleting it', () async {
      final file = File('${dir.path}/p.json')..writeAsStringSync('{ broken');
      final store = await FileProjectStore.open(file);

      await store.setAside();

      final names = dir.listSync().map((e) => e.uri.pathSegments.last);
      expect(names, hasLength(1));
      expect(names.single, startsWith('p.json.broken-'));
    });
  });

  group('robustness', () {
    test('a set-aside that fails makes the Project read only', () async {
      final store = _FailingSetAside('{ broken');
      final container = _container(store);

      container
          .read(ledControllersProvider.notifier)
          .add(name: 'Stage left', endpoint: _stage);
      await container.read(projectProvider.notifier).saved;

      expect(store.saves, 0);
      expect(container.read(projectProvider.notifier).readOnly, isTrue);
    });

    test('an unreadable file is set aside like a broken one', () async {
      final dir = Directory.systemTemp.createTempSync('project');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/p.json')
        ..writeAsBytesSync([0xFF, 0xFE, 0x00, 0xC3]);

      final store = await FileProjectStore.open(file);
      final container = _container(store);

      expect(container.read(ledControllersProvider), [demoLedController]);
      await container.read(projectProvider.notifier).saved;
      expect(
        dir.listSync().map((e) => e.uri.pathSegments.last).single,
        startsWith('p.json.broken-'),
      );
    });
  });
}

/// Keeps its content, but setting it aside fails.
final class _FailingSetAside implements ProjectStore {
  _FailingSetAside(this.content);

  @override
  String? content;

  var saves = 0;

  @override
  Future<void> save(String json) async => saves++;

  @override
  Future<void> setAside() async => throw const FileSystemException('locked');
}
