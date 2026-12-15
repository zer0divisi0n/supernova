import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';

/// The app theme: forui neutral, dark by default. Touch sizes on phones and
/// tablets, desktop sizes elsewhere. The one place to customise colours.
FThemeData appTheme({required bool dark}) {
  final colors = dark ? FTheme.neutral.dark : FTheme.neutral.light;
  final touch =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  return touch ? colors.touch : colors.desktop;
}
