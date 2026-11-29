import 'dart:ui';

const Set<String> supportedLanguageCodes = {
  'en',
  'it',
  'de',
  'fr',
  'ru',
};

String resolveLocaleCode(String setting, Locale systemLocale) {
  if (setting != 'system') return setting;
  final code = systemLocale.languageCode;
  return supportedLanguageCodes.contains(code) ? code : 'en';
}
