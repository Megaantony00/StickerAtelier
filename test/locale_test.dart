import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/settings/locale_utils.dart';

void main() {
  test('system locale uses a supported language', () {
    expect(resolveLocaleCode('system', const Locale('it')), 'it');
    expect(resolveLocaleCode('system', const Locale('en')), 'en');
  });

  test('unsupported system locale falls back to English', () {
    expect(resolveLocaleCode('system', const Locale('es')), 'en');
  });

  test('an explicit language overrides the system locale', () {
    expect(resolveLocaleCode('it', const Locale('de')), 'it');
  });
}
