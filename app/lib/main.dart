import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supernova_core/supernova_core.dart';

import 'app.dart';
import 'licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  ProjectStore store;
  try {
    final folder = await getApplicationSupportDirectory();
    await folder.create(recursive: true);
    store = await FileProjectStore.open(
      File('${folder.path}${Platform.pathSeparator}project.json'),
    );
  } on Object {
    // The app still starts; the Project is read only and the user is warned.
    store = const UnavailableProjectStore();
  }
  runApp(
    ProviderScope(
      overrides: [projectStoreProvider.overrideWithValue(store)],
      child: const SupernovaApp(),
    ),
  );
}
