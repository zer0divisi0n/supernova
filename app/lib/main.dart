import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'licenses.dart';

void main() {
  registerLicenses();
  runApp(const ProviderScope(child: SupernovaApp()));
}
