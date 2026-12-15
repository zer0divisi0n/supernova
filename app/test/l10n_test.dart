import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova/l10n/catalog_text.dart';
import 'package:supernova/l10n/error_text.dart';
import 'package:supernova/l10n/generated/app_localizations.dart';
import 'package:supernova_core/supernova_core.dart';

/// Every translation key the command catalog uses.
Iterable<String> _catalogKeys() sync* {
  for (final command in catalog) {
    yield command.label;
    for (final parameter in command.parameters) {
      yield parameter.label;
      if (parameter is ChoiceParameter) {
        for (final choice in parameter.choices) {
          yield choice.label;
        }
      }
    }
  }
}

Set<String> _arbKeys(String language) =>
    (jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
            as Map<String, Object?>)
        .keys
        .where((key) => !key.startsWith('@'))
        .toSet();

void main() {
  for (final language in ['en', 'de']) {
    final l10n = lookupAppLocalizations(Locale(language));

    test('every catalog text exists in $language', () {
      final missing = [
        for (final key in _catalogKeys())
          if (catalogText(l10n, key) == key) key,
      ];
      expect(missing, isEmpty);
    });

    test('errors are translated in $language', () {
      final errors = <Object>[
        const TransportTimeout(Duration(seconds: 2)),
        const TransportClosed(),
        const RequestRejected(0x01),
        const NotConnected(),
        const InvalidInput('percent', 101, 'an integer from 0 to 100'),
        const FrameException(FrameError.badChecksum),
        const Superseded(),
      ];
      final texts = [for (final error in errors) errorText(l10n, error)];

      expect(texts.toSet(), hasLength(errors.length));
      expect(texts, everyElement(isNot(contains('Exception'))));
      expect(errorText(l10n, StateError('boom')), l10n.errorUnknown);
    });
  }

  test('rejected writes name the ack', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(errorText(l10n, const RequestRejected(0x0A)), contains('0x0A'));
  });

  test('invalid input names the parameter', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(
      errorText(l10n, const InvalidInput('percent', 101, '0 to 100')),
      contains(catalogText(l10n, 'parameterPercent')),
    );
  });

  test('German translates every key', () {
    expect(_arbKeys('en').difference(_arbKeys('de')), isEmpty);
  });
}
