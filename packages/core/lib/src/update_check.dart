// Update check (#55): asks GitHub Releases whether a newer version exists.
// Opt-in: it contacts api.github.com only when the user allowed it.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_check.g.dart';

/// Loads the text behind [uri].
typedef Fetch = Future<String> Function(Uri uri);

sealed class UpdateResult {
  const UpdateResult();
}

final class UpToDate extends UpdateResult {
  const UpToDate();
}

final class UpdateAvailable extends UpdateResult {
  const UpdateAvailable(this.version, this.url);

  final String version;

  /// The release page.
  final Uri url;
}

/// The check failed (offline, rate limit, unexpected answer).
final class UpdateUnknown extends UpdateResult {
  const UpdateUnknown(this.error);

  final Object error;
}

final latestReleaseUri = Uri.parse(
  'https://api.github.com/repos/zer0divisi0n/supernova/releases/latest',
);

/// Compares [current] with the latest published release. Never throws.
Future<UpdateResult> checkForUpdate({
  required String current,
  Fetch fetch = fetchOverHttps,
}) async {
  try {
    final release =
        jsonDecode(await fetch(latestReleaseUri)) as Map<String, Object?>;
    if (release['draft'] == true || release['prerelease'] == true) {
      return const UpToDate();
    }
    final tag = release['tag_name'] as String;
    final version = tag.startsWith('v') ? tag.substring(1) : tag;
    if (compareVersions(version, current) <= 0) return const UpToDate();
    return UpdateAvailable(version, Uri.parse(release['html_url'] as String));
  } on Object catch (error) {
    return UpdateUnknown(error);
  }
}

/// Orders `major.minor.patch` versions numerically. A build number (`+7`)
/// is ignored; a pre-release (`-beta.1`) comes before its release. Throws
/// [FormatException] for anything else.
int compareVersions(String a, String b) {
  final (aCore, aPre) = _parse(a);
  final (bCore, bPre) = _parse(b);
  for (var i = 0; i < 3; i++) {
    final order = aCore[i].compareTo(bCore[i]);
    if (order != 0) return order;
  }
  if (aPre == bPre) return 0;
  if (aPre == null) return 1;
  if (bPre == null) return -1;
  return aPre.compareTo(bPre);
}

(List<int>, String?) _parse(String version) {
  final match = RegExp(
    r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+[0-9A-Za-z.-]+)?$',
  ).firstMatch(version);
  if (match == null) throw FormatException('Not a version: $version');
  return (
    [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)],
    match.group(4),
  );
}

/// GET over HTTPS with the headers GitHub asks for, 10 s timeout.
Future<String> fetchOverHttps(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(uri)
      ..headers.set(HttpHeaders.userAgentHeader, 'Supernova')
      ..headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close(force: true);
  }
}

/// The running app's version; the app overrides it at start.
@Riverpod(keepAlive: true)
String appVersion(Ref ref) => '0.0.0';

/// How the update check loads data; tests override it.
@Riverpod(keepAlive: true)
Fetch updateFetch(Ref ref) => fetchOverHttps;

/// The last update check; null until one ran. Runs only when asked: at
/// start if the user opted in, or on "Check now".
@Riverpod(keepAlive: true)
class UpdateCheck extends _$UpdateCheck {
  @override
  AsyncValue<UpdateResult>? build() => null;

  Future<void> check() async {
    state = const AsyncLoading();
    final result = await checkForUpdate(
      current: ref.read(appVersionProvider),
      fetch: ref.read(updateFetchProvider),
    );
    if (ref.mounted) state = AsyncData(result);
  }
}
