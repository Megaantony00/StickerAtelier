import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English and Italian ARB files expose the same keys', () async {
    final en = jsonDecode(await File('lib/l10n/app_en.arb').readAsString())
        as Map<String, dynamic>;
    final it = jsonDecode(await File('lib/l10n/app_it.arb').readAsString())
        as Map<String, dynamic>;

    final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
    final itKeys = it.keys.where((key) => !key.startsWith('@')).toSet();

    expect(itKeys.difference(enKeys), isEmpty);
    expect(enKeys.difference(itKeys), isEmpty);
  });

  test('Italian locale is part of the generated supported locales', () async {
    final generated =
        await File('lib/generated/intl/app_localizations.dart').readAsString();
    expect(generated, contains("Locale('it')"));
  });
}
