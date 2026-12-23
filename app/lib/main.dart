import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supernova_core/supernova_core.dart';

import 'app.dart';
import 'crash_reporter.dart';
import 'keychain.dart';
import 'licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  final separator = Platform.pathSeparator;
  Directory? folder;
  ProjectStore store;
  try {
    folder = await getApplicationSupportDirectory();
    await folder.create(recursive: true);
    store = await FileProjectStore.open(
      File('${folder.path}${separator}project.json'),
    );
  } on Object {
    // The app still starts; the Project is read only and the user is warned.
    store = const UnavailableProjectStore();
  }
  LogSink? logSink;
  if (folder != null) {
    try {
      await Directory('${folder.path}${separator}logs').create();
      logSink = FileLogSink(
        File('${folder.path}${separator}logs${separator}supernova.log'),
      );
    } on Object {
      logSink = null;
    }
  }
  final version = await PackageInfo.fromPlatform()
      .then((info) => info.version)
      .catchError((Object _) => '0.0.0');
  final crashes = Directory(
    '${(folder ?? Directory.systemTemp).path}${separator}crashes',
  );
  late final CrashReporter reporter;
  final container = ProviderContainer(
    overrides: [
      projectStoreProvider.overrideWithValue(store),
      logSinkProvider.overrideWithValue(logSink),
      crashReporterProvider.overrideWith((ref) => reporter),
      appVersionProvider.overrideWithValue(version),
      secretStoreProvider.overrideWithValue(
        // The data-protection keychain needs a provisioning profile under
        // Developer ID; the login keychain works without one.
        KeychainSecretStore(
          const FlutterSecureStorage(
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          ),
        ),
      ),
    ],
  );
  reporter = CrashReporter(crashes, container.read(logProvider.notifier))
    ..install();
  container.read(logProvider.notifier).info('app', 'Started $version');
  // Opt-in: only if the user allowed the check at start.
  if (container.read(projectProvider).settings.checkForUpdates) {
    unawaited(container.read(updateCheckProvider.notifier).check());
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SupernovaApp(),
    ),
  );
}
