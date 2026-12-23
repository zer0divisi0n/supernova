import 'dart:convert';

import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

/// A fetch that answers with GitHub's latest-release JSON.
Fetch _release(String tag, {bool prerelease = false, bool draft = false}) =>
    (uri) async => jsonEncode({
      'tag_name': tag,
      'html_url': 'https://github.com/zer0divisi0n/supernova/releases/tag/$tag',
      'prerelease': prerelease,
      'draft': draft,
    });

void main() {
  test('asks GitHub for the latest release', () async {
    Uri? asked;
    await checkForUpdate(
      current: '0.1.0',
      fetch: (uri) async {
        asked = uri;
        return '{}';
      },
    );

    expect(
      asked,
      Uri.parse(
        'https://api.github.com/repos/zer0divisi0n/supernova/releases/latest',
      ),
    );
  });

  test('a newer release is offered', () async {
    final result = await checkForUpdate(
      current: '0.1.0',
      fetch: _release('v0.2.0'),
    );

    expect(result, isA<UpdateAvailable>());
    final available = result as UpdateAvailable;
    expect(available.version, '0.2.0');
    expect(available.url.path, endsWith('/v0.2.0'));
  });

  test('the same or an older release is not offered', () async {
    expect(
      await checkForUpdate(current: '0.2.0', fetch: _release('v0.2.0')),
      isA<UpToDate>(),
    );
    expect(
      await checkForUpdate(current: '0.3.0', fetch: _release('v0.2.0')),
      isA<UpToDate>(),
    );
  });

  test('drafts and pre-releases are ignored', () async {
    expect(
      await checkForUpdate(
        current: '0.1.0',
        fetch: _release('v0.2.0', prerelease: true),
      ),
      isA<UpToDate>(),
    );
    expect(
      await checkForUpdate(
        current: '0.1.0',
        fetch: _release('v0.2.0', draft: true),
      ),
      isA<UpToDate>(),
    );
  });

  test('network and format errors make the result unknown', () async {
    expect(
      await checkForUpdate(
        current: '0.1.0',
        fetch: (_) async => throw const FormatException('offline'),
      ),
      isA<UpdateUnknown>(),
    );
    expect(
      await checkForUpdate(current: '0.1.0', fetch: (_) async => 'not json'),
      isA<UpdateUnknown>(),
    );
    expect(
      await checkForUpdate(current: '0.1.0', fetch: _release('nightly')),
      isA<UpdateUnknown>(),
    );
  });

  group('compareVersions', () {
    test('numbers, not text', () {
      expect(compareVersions('1.10.0', '1.9.0'), greaterThan(0));
      expect(compareVersions('2.0.0', '10.0.0'), lessThan(0));
      expect(compareVersions('1.2.3', '1.2.3'), 0);
    });

    test('build numbers are ignored, pre-releases come first', () {
      expect(compareVersions('1.2.3+7', '1.2.3+1'), 0);
      expect(compareVersions('1.2.3-beta.1', '1.2.3'), lessThan(0));
    });
  });
}
